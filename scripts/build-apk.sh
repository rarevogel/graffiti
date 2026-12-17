#!/usr/bin/env bash
# Bouwt dist/Graffiti.apk: een kleine WebView-app die dist/index.html toont.
#
# Benodigd: Java 11+, apktool (https://apktool.org) en uber-apk-signer
# (https://github.com/patrickfav/uber-apk-signer). Geef de paden op via:
#   APKTOOL=/pad/naar/apktool.jar  SIGNER=/pad/naar/uber-apk-signer.jar
# Standaard worden ze in tools/ gezocht.
#
# Ondertekenen gebeurt met keystore/graffiti.jks. Bestaat die niet, dan wordt er
# een nieuwe sleutel gemaakt. Bewaar die goed: updates van de app moeten met
# dezelfde sleutel ondertekend zijn. Zet hem NIET in git (staat in .gitignore).
set -euo pipefail
cd "$(dirname "$0")/.."

APKTOOL="${APKTOOL:-tools/apktool.jar}"
SIGNER="${SIGNER:-tools/uber-apk-signer.jar}"
KS="${KEYSTORE:-keystore/graffiti.jks}"
KS_ALIAS="${KEYSTORE_ALIAS:-graffiti}"
KS_PASS="${KEYSTORE_PASS:-graffiti}"

[ -f dist/index.html ] || python3 scripts/build-html.py
for f in "$APKTOOL" "$SIGNER"; do
  [ -f "$f" ] || { echo "Niet gevonden: $f (zie README)"; exit 1; }
done

if [ ! -f "$KS" ]; then
  mkdir -p "$(dirname "$KS")"
  keytool -genkeypair -keystore "$KS" -alias "$KS_ALIAS" -keyalg RSA -keysize 2048 \
    -validity 10000 -storepass "$KS_PASS" -keypass "$KS_PASS" -dname "CN=Graffiti"
fi

BUILD=build/android
rm -rf "$BUILD" && mkdir -p "$BUILD"
cp -r android/. "$BUILD/"
mkdir -p "$BUILD/assets" && cp dist/index.html "$BUILD/assets/index.html"

java -jar "$APKTOOL" b "$BUILD" -o build/graffiti-unsigned.apk
java -jar "$SIGNER" -a build/graffiti-unsigned.apk --ks "$KS" --ksAlias "$KS_ALIAS" \
  --ksPass "$KS_PASS" --ksKeyPass "$KS_PASS" -o build/signed
cp build/signed/graffiti-aligned-signed.apk dist/Graffiti.apk
echo "dist/Graffiti.apk gebouwd"
