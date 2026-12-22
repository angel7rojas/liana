#!/usr/bin/env bash
# Convierte un checkout de RustDesk (con submódulos) en Liana:
# nombre, servidor propio, clave del servidor y paleta verde musgo.
#
# Uso, desde la raíz del fork:
#   bash aplicar-marca.sh liana.tudominio.com 'CLAVE_PUBLICA_DEL_SERVIDOR='
#
# Se corre en GitHub Actions justo después del checkout (ver LEEME.md),
# así el submódulo hbb_common no necesita un fork propio.
set -euo pipefail

HOST="${1:?Falta el servidor (ej. liana.tudominio.com)}"
KEY="${2:?Falta la clave pública del servidor (data/id_ed25519.pub)}"
CFG=libs/hbb_common/src/config.rs
UI=flutter/lib/common.dart

[ -f "$CFG" ] || { echo "No encuentro $CFG: ¿bajaste los submódulos?"; exit 1; }
[ -f "$UI" ]  || { echo "No encuentro $UI: ¿estás en la raíz del fork?"; exit 1; }

# 1. Nombre, servidor y clave
sed -i \
  -e 's|RwLock::new("RustDesk".to_owned())|RwLock::new("Liana".to_owned())|' \
  -e "s|^pub const RENDEZVOUS_SERVERS: &\[&str\] = &\[.*\];|pub const RENDEZVOUS_SERVERS: \&[\&str] = \&[\"$HOST\"];|" \
  -e "s|^pub const RS_PUB_KEY: &str = \".*\";|pub const RS_PUB_KEY: \&str = \"$KEY\";|" \
  "$CFG"

# 2. Paleta: azul de RustDesk -> verde musgo
sed -i \
  -e 's|Color accent = Color(0xFF0071FF)|Color accent = Color(0xFF4F6128)|' \
  -e 's|Color accent50 = Color(0x770071FF)|Color accent50 = Color(0x774F6128)|' \
  -e 's|Color accent80 = Color(0xAA0071FF)|Color accent80 = Color(0xAA4F6128)|' \
  -e 's|Color idColor = Color(0xFF00B6F0)|Color idColor = Color(0xFF3C4A1D)|' \
  -e 's|Color button = Color(0xFF2C8CFF)|Color button = Color(0xFF5B7030)|' \
  "$UI"

# 3. Íconos de Liana (los genera liana/marca/icon.svg)
M=liana/marca
cp "$M/icon.ico"  res/icon.ico
cp "$M/icon.ico"  flutter/windows/runner/resources/app_icon.ico
cp "$M/tray.ico"  res/tray-icon.ico
cp "$M/256.png"   res/icon.png
cp "$M/32.png"    res/32x32.png
cp "$M/64.png"    res/64x64.png
cp "$M/128.png"   res/128x128.png
cp "$M/256.png"   res/128x128@2x.png
cp "$M/1024.png"  res/mac-icon.png
cp "$M/icon.svg"  flutter/assets/icon.svg
cp "$M/icon.svg"  res/icon.svg 2>/dev/null || true

HOME_PAGE=flutter/lib/desktop/pages/desktop_home_page.dart
CONN_PAGE=flutter/lib/desktop/pages/connection_page.dart

# 4. Cartel de "Instalar": de rosa a verde musgo
sed -i \
  -e 's|Color.fromARGB(255, 226, 66, 188),|Color.fromARGB(255, 79, 97, 40),|' \
  -e 's|Color.fromARGB(255, 244, 114, 124),|Color.fromARGB(255, 120, 142, 70),|' \
  "$HOME_PAGE"

# 5. Sin el link "configure su propio servidor": Liana ya trae el suyo
sed -i 's|_svcIsUsingPublicServer.value),|false),|' "$CONN_PAGE"

# 6. Tema claro (blanco) por defecto; "seguir al sistema" sigue disponible
sed -i \
  -e "s|get defaultOptionTheme => isCustomClient ? 'system' : '';|get defaultOptionTheme => 'system';|" \
  -e 's|    return themeModeFromString(bind.mainGetLocalOption(key: kCommConfKeyTheme));|    final v = bind.mainGetLocalOption(key: kCommConfKeyTheme);\n    return v.isEmpty ? ThemeMode.light : themeModeFromString(v);|' \
  "$UI"

# 7. Comprobación: si upstream cambió algo, que falle en vez de compilar a medias
fail=0
grep -q 'Color.fromARGB(255, 79, 97, 40)' "$HOME_PAGE"        || { echo "No se cambió el cartel de instalar"; fail=1; }
grep -q '_svcIsUsingPublicServer.value),' "$CONN_PAGE"       && { echo "No se ocultó el link del servidor"; fail=1; }
grep -q "get defaultOptionTheme => 'system';" "$UI"          || { echo "No se cambió el tema por defecto (1)"; fail=1; }
grep -q 'v.isEmpty ? ThemeMode.light' "$UI"                  || { echo "No se cambió el tema por defecto (2)"; fail=1; }
cmp -s "$M/icon.ico" res/icon.ico                            || { echo "No se copió el ícono"; fail=1; }
grep -q 'RwLock::new("Liana".to_owned())' "$CFG"            || { echo "No se cambió APP_NAME"; fail=1; }
grep -q "RENDEZVOUS_SERVERS: &\[&str\] = &\[\"$HOST\"\]" "$CFG" || { echo "No se cambió el servidor"; fail=1; }
grep -qF "RS_PUB_KEY: &str = \"$KEY\"" "$CFG"                || { echo "No se cambió la clave"; fail=1; }
grep -q 'Color accent = Color(0xFF4F6128)' "$UI"              || { echo "No se cambió el color principal"; fail=1; }
[ $fail -eq 0 ] || { echo "La marca quedó incompleta: revisá si RustDesk movió estas líneas."; exit 1; }

echo "Marca Liana aplicada: servidor $HOST"
