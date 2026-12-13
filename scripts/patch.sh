#!/usr/bin/env bash
set -euo pipefail
REPO="$(cd "$(dirname "$0")/.." && pwd)"
IN="$(realpath "$1")"; OUT="$(realpath -m "$2")"
WORK="$(mktemp -d)"
cp "$IN" "$WORK/app.apk"
cd "$WORK"

echo "== 1. Quitar idiomas que no son espanol =="
if [ "${KEEP_LANGS:-0}" != "1" ]; then
  for l in ru de fr it; do
    zip -q -d app.apk "assets/engine/lang/$l.toml" || true
  done
fi

echo "== 2. Parches de interfaz =="
mkdir ui
unzip -q app.apk assets/ui/index.html -d ui
for p in "$REPO"/patches/*.py; do
  echo "-> $(basename "$p")"
  python3 "$p" ui/assets/ui/index.html
done
(cd ui && zip -q "$WORK/app.apk" assets/ui/index.html)

echo "== 3. Quitar firma original =="
zip -q -d app.apk 'META-INF/*.RSA' 'META-INF/*.SF' 'META-INF/*.MF' 'META-INF/*.DSA' 'META-INF/*.EC' || true

echo "== 4. Alinear =="
BT="$(ls -d "$ANDROID_HOME"/build-tools/* | sort -V | tail -1)"
"$BT/zipalign" -p -f 4 app.apk aligned.apk

echo "== 5. Firmar =="
KS="${KEYSTORE_FILE:-$WORK/ks.jks}"; PASS="${KEYSTORE_PASS:-android123}"
if [ ! -f "$KS" ]; then
  keytool -genkeypair -keystore "$KS" -storepass "$PASS" -keypass "$PASS" \
    -alias key -keyalg RSA -keysize 2048 -validity 10000 -dname "CN=NVForever ES"
fi
"$BT/apksigner" sign --ks "$KS" --ks-pass "pass:$PASS" --ks-key-alias key --out "$OUT" aligned.apk
"$BT/apksigner" verify "$OUT" && echo "OK -> $OUT"
