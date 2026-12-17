# Graffiti — Palm OS-speler voor browser en Android

<img src="icon/icon-512.png" width="96" align="right" alt="Graffiti-icoon">

Graffiti is een eenvoudige speler voor oude **Palm OS-software**. Je laadt een Palm-ROM, zet je `.prc`-, `.pdb`- en `.zip`-bestanden in een bibliotheek en tikt erop om ze te installeren en te starten. Alles zit in **één `index.html`** die vanaf je eigen schijf werkt (geen webserver nodig), plus een kleine **Android-app** die hetzelfde bestand toont.

De emulatie zelf komt van [CloudpilotEmu](https://github.com/cloudpilot-emu/cloudpilot-emu) van Christian Speckner (embedded-versie, via npm). Graffiti is de schil eromheen: ROM-beheer, bibliotheek, pixel-perfecte weergave en de Android-verpakking.

*English summary: Graffiti is a single-file Palm OS player (browser + Android WebView app) built on CloudpilotEmu embedded. Load your own ROM, keep a library of PRC/PDB/ZIP files, tap to install and launch. GPL-3.0-or-later.*

## Functies

- **Eén bestand**: `index.html` bevat de emulator (WebAssembly ingepakt), werkt offline vanaf `file://`.
- **ROM-beheer**: meerdere ROM's bewaren, laatst gebruikte start vanzelf op.
  - OS 1–4: Pilot, Palm III-serie, m500-serie, Sony CLIÉ, HandEra en meer.
  - OS 5: Tungsten E2 (ROM + NAND) en **rePalm paravirtualized** met keuze uit resolutie (160×160 t/m 480×720) en geheugen (16–128 MB).
  - Een los NAND-bestand wordt herkend; daarna vraagt Graffiti om de bijbehorende ROM.
- **Bibliotheek**: `.prc`, `.pdb`, `.pqa` en `.zip` toevoegen (meerdere tegelijk of slepen), Palm-naam en type/creator worden uitgelezen, zoeken, tik = installeren en starten.
- **Auto-installatie**: de embedded emulator kan de Palm-toestand niet bewaren en start telkens schoon. Vink *auto* aan bij programma's die na elke start vanzelf opnieuw geïnstalleerd moeten worden.
- **Pixel-perfect**: het beeld wordt alleen met hele factoren vergroot (in echte schermpixels, ook bij 125%/150%-schaling), en op een hele pixel uitgelijnd. Schakelbaar naar *Passend*. Volledig-schermmodus verbergt de rest van de interface.
- **Bediening**: reset, harde reset, reset zonder extensies, spelmodus (toetsenbord → hardwareknoppen), geluid, draaien.
- **Opslag** in IndexedDB van de browser; ROM's en software blijven op je eigen apparaat.

## Gebruik

1. Open `index.html` in een moderne browser (Firefox, Chrome, Edge) of installeer `Graffiti.apk` op Android.
2. Tik op **ROM** → **+ ROM** en kies je ROM. Voor een Tungsten E2 kies je ROM én NAND samen.
3. Bij een rePalm-ROM: tik op **⚙** naast de ROM, kies scherm en geheugen, **Opslaan en starten**.
4. Open **Bibliotheek** → **+ Toevoegen**, kies je Palm-bestanden en tik op een programma.

### Welke ROM?

| Doel | Aanrader |
|---|---|
| Algemene kleurensoftware (OS 3.5–4) | Palm m515 |
| Oudere software | Palm IIIc |
| Sony hi-res (320×320, OS 4) | CLIÉ PEG-N700C/N710C |
| OS 5 / hi-res+ | rePalm paravirtualized (320×480), of Tungsten E2 |

Tungsten T3-ROM's en de *Garnet*- en *Cobalt*-simulator-ROM's worden niet door CloudpilotEmu ondersteund.

> **ROM's worden niet meegeleverd.** Palm-ROM's zijn auteursrechtelijk beschermd; gebruik een dump van je eigen apparaat. Zet ROM's en Palm-software niet in deze repository (`.gitignore` sluit ze uit).

### Beperkingen

- De toestand van de Palm wordt niet bewaard tussen sessies (gebruik *auto*).
- OS 5-emulatie is zwaar; op tragere Android-toestellen kan het haperen. Toetsenbordinvoer, klembord en netwerk zijn onder OS 5 niet beschikbaar (beperking van CloudpilotEmu).
- Volledig scherm werkt in de browser; in de Android-app niet.

## Zelf bouwen

### index.html

Benodigd: Node.js/npm en Python 3.

```bash
npm install          # haalt cloudpilot-emu-embedded 2.3.1 op
npm run build        # → dist/index.html
```

`scripts/build-html.py` voegt `src/template.html` samen met de emulator. Het past twee kleine patches toe op de CloudpilotEmu-bundel (zie commentaar in het script): webpack-`publicPath` voor een inline script, en tekenen op schaal 1 zodat pixels niet ongelijk worden bij een gebroken `devicePixelRatio`. Bij een andere versie van `cloudpilot-emu-embedded` controleert het script of de patches nog passen.

### Android-app

Benodigd: Java 11+, [apktool](https://apktool.org) en [uber-apk-signer](https://github.com/patrickfav/uber-apk-signer). Zet de jars in `tools/` (of geef paden op via `APKTOOL=` en `SIGNER=`).

```bash
mkdir -p tools
curl -L -o tools/apktool.jar https://github.com/iBotPeaches/Apktool/releases/download/v2.10.0/apktool_2.10.0.jar
curl -L -o tools/uber-apk-signer.jar https://github.com/patrickfav/uber-apk-signer/releases/download/v1.3.0/uber-apk-signer-1.3.0.jar
npm run apk          # → dist/Graffiti.apk
```

De app is bewust minimaal en heeft geen Android SDK of Gradle nodig: de map `android/` bevat het manifest, de iconen en twee kleine klassen in **smali** (`MainActivity` met een fullscreen WebView die `assets/index.html` laadt, en `Chrome`, een `WebChromeClient` die de bestandskiezer van Android koppelt aan `<input type="file">`, inclusief meerdere bestanden tegelijk). apktool zet dit om naar een APK; uber-apk-signer lijnt uit en ondertekent (v1/v2/v3).

**Ondertekening**: zonder bestaande sleutel maakt het script `keystore/graffiti.jks` aan (wachtwoord via `KEYSTORE_PASS`, standaard `graffiti`). Bewaar die sleutel: een nieuwe versie kan alleen over een geïnstalleerde app heen als hij met dezelfde sleutel is ondertekend. De keystore staat in `.gitignore`.

minSdk 21 (Android 5), targetSdk 29.

## Projectstructuur

```
src/template.html        interface en logica (HTML/CSS/JS), met markeringen voor de emulator
scripts/build-html.py    bouwt dist/index.html
scripts/build-apk.sh     bouwt en ondertekent dist/Graffiti.apk
android/                 apktool-project: manifest, iconen, smali-code
icon/                    icoon (bron als canvas-tekening + 512 px PNG)
```

## Licentie

Graffiti valt onder de **GNU General Public License v3.0 of later** (zie `LICENSE`), omdat het CloudpilotEmu bevat en verspreidt. CloudpilotEmu © Christian Speckner, GPL-3.0-or-later. CloudpilotEmu gebruikt voor OS 5 uARM van Dmitry Grinberg. Palm OS is een handelsmerk van de respectieve eigenaren; dit project is daar niet aan verbonden.
