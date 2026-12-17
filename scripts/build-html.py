#!/usr/bin/env python3
"""Bouwt dist/index.html: één zelfstandig bestand met de emulator ingebakken.

Neemt src/template.html en voegt daar CloudpilotEmu embedded (uit node_modules) aan toe:
- de JavaScript-bundel komt inline in een <script>-blok;
- de WebAssembly-modules en workers gaan gzip + base64 in het bestand en worden
  in de browser met DecompressionStream uitgepakt naar blob-URL's.
Daardoor werkt index.html ook vanaf file:// en in een Android-WebView, zonder webserver.
"""
import base64
import gzip
import json
import pathlib
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
DIST = ROOT / 'node_modules' / 'cloudpilot-emu-embedded' / 'dist'
TEMPLATE = ROOT / 'src' / 'template.html'
OUT = ROOT / 'dist' / 'index.html'

if not DIST.exists():
    sys.exit('node_modules/cloudpilot-emu-embedded ontbreekt — voer eerst "npm install" uit.')

js = (DIST / 'cloudpilot-emu.js').read_text(encoding='utf-8')
js = js.replace('//# sourceMappingURL=cloudpilot-emu.js.map', '')

# 1) Inline script heeft geen src: webpack kan zijn publicPath dan niet raden.
#    Alle URL's geven we zelf mee, dus een willekeurige waarde volstaat.
PATCH_PUBLICPATH = ('if(!t)throw new Error("Automatic publicPath is not supported in this browser");',
                    'if(!t)t=location.href;')
# 2) CloudpilotEmu tekent op schaal × devicePixelRatio. Bij een gebroken waarde (bijv. 1,25)
#    worden Palm-pixels ongelijk breed. Wij tekenen op schaal 1 en vergroten zelf met hele factoren.
PATCH_PIXELRATIO = ('pixelRatio(){return devicePixelRatio}', 'pixelRatio(){return 1}')

for old, new in (PATCH_PUBLICPATH, PATCH_PIXELRATIO):
    if old not in js:
        sys.exit(f'Patch niet gevonden in cloudpilot-emu.js (andere versie?): {old[:50]}…')
    js = js.replace(old, new)

if '</script' in js:
    sys.exit('De bundel bevat "</script" en kan niet inline worden opgenomen.')


def packed(name: str) -> str:
    return base64.b64encode(gzip.compress((DIST / name).read_bytes(), 9, mtime=0)).decode('ascii')


assets = {
    'cloudpilot_wasm': packed('cloudpilot_web.wasm'),
    'uarm_wasm': packed('uarm_web.wasm'),
    'uarm_worker': packed('uarm-worker.js'),
    'pcm_worklet': packed('pcm-worklet.js'),
}

html = TEMPLATE.read_text(encoding='utf-8')
for marker in ('/*__CLOUDPILOT_JS__*/', '/*__ASSETS__*/{}'):
    if marker not in html:
        sys.exit(f'Markering {marker} ontbreekt in src/template.html')
html = html.replace('/*__CLOUDPILOT_JS__*/', js).replace('/*__ASSETS__*/{}', json.dumps(assets))

OUT.parent.mkdir(exist_ok=True)
OUT.write_text(html, encoding='utf-8')
print(f'{OUT.relative_to(ROOT)} gebouwd ({OUT.stat().st_size / 1e6:.1f} MB)')
