#!/usr/bin/env bash
# Parchea el APK base: deja solo español, quita firma original, alinea y firma.
# Uso: scripts/patch.sh base.apk salida.apk
set -euo pipefail
IN="$1"; OUT="$2"
WORK="$(mktemp -d)"
cp "$IN" "$WORK/app.apk"
cd "$WORK"

echo "== 1. Quitar idiomas que no son español =="
# Cambia KEEP_LANGS=1 si el juego falla al arrancar sin ellos.
if [ "${KEEP_LANGS:-0}" != "1" ]; then
  for l in ru de fr it; do
    zip -q -d app.apk "assets/engine/lang/$l.toml" || true
  done
fi

echo "== 2. Parches extra (partes siguientes) =="
# Aquí irán: quitar enlaces, splash del dev, etc.
# for p in "$GITHUB_WORKSPACE"/patches/*.sh; do [ -f "$p" ] && bash "$p" app.apk; done

echo "== 3. Quitar firma original =="
zip -q -d app.apk 'META-INF/*.RSA' 'META-INF/*.SF' 'META-INF/*.MF' 'META-INF/*.DSA' 'META-INF/*.EC' || true

echo "== 4. Alinear (-p mantiene las .so sin comprimir) =="
BT="$(ls -d "$ANDROID_HOME"/build-tools/* | sort -V | tail -1)"
"$BT/zipalign" -p -f 4 app.apk aligned.apk

echo "== 5. Firmar =="
KS="${KEYSTORE_FILE:-$WORK/ks.jks}"; PASS="${KEYSTORE_PASS:-android123}"
if [ ! -f "$KS" ]; then
  echo "AVISO: sin keystore propio, generando una temporal (no podras actualizar sobre instalaciones previas)."
  keytool -genkeypair -keystore "$KS" -storepass "$PASS" -keypass "$PASS" \
    -alias key -keyalg RSA -keysize 2048 -validity 10000 -dname "CN=NVForever ES"
fi
"$BT/apksigner" sign --ks "$KS" --ks-pass "pass:$PASS" --ks-key-alias key --out "$OUT" aligned.apk
"$BT/apksigner" verify "$OUT" && echo "OK -> $OUT"
