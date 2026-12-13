# NVForever ES (copia personal)

Parche de reempaquetado: deja el APK solo en español y sin enlaces del dev.
**Repo privado. No subas el APK al código ni lo compartas: contiene el motor y
material de terceros. Respeta la licencia/LEGAL del proyecto original.**
Necesitas tus propios archivos del juego (Fallout NV / FO3) legítimos.

## Pasos (una sola vez)
1. Crea un repo **privado** en GitHub.
2. Sube estos archivos con la misma estructura:
   `README.md`, `scripts/patch.sh`, `.github/workflows/build.yml`
   (en la web: Add file > Create new file, escribiendo la ruta completa en el nombre).
3. Ve a **Releases > Create a new release**:
   - Tag: `base`
   - Adjunta `Fallout_Droid_2_0_0-alpha56.apk` (los Releases admiten hasta 2 GB; el código no admite >100 MB).
   - Publica.
4. (Recomendado) Keystore propia para poder actualizar sin desinstalar:
   `keytool -genkeypair -keystore ks.jks -alias key -keyalg RSA -keysize 2048 -validity 10000`
   luego `base64 -w0 ks.jks` y guárdalo en **Settings > Secrets > Actions** como
   `KEYSTORE_B64`, y la clave como `KEYSTORE_PASS`.
   Sin esto, cada build se firma con una clave temporal distinta.

## Compilar
**Actions > Construir APK > Run workflow.** Al terminar, descarga `NVForever-ES` desde *Artifacts*.

## Estado
- [x] Parte 1: repo + solo español (quita ru/de/fr/it)
- [ ] Parte 2: verificar que el juego arranque en español y fijar idioma por defecto
- [ ] Parte 3: quitar enlace t.me y splash del dev
- [ ] Parte 4: pruebas y ajustes
