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

# 3. Comprobación: si upstream cambió algo, que falle en vez de compilar a medias
fail=0
grep -q 'RwLock::new("Liana".to_owned())' "$CFG"            || { echo "No se cambió APP_NAME"; fail=1; }
grep -q "RENDEZVOUS_SERVERS: &\[&str\] = &\[\"$HOST\"\]" "$CFG" || { echo "No se cambió el servidor"; fail=1; }
grep -qF "RS_PUB_KEY: &str = \"$KEY\"" "$CFG"                || { echo "No se cambió la clave"; fail=1; }
grep -q 'Color accent = Color(0xFF4F6128)' "$UI"              || { echo "No se cambió el color principal"; fail=1; }
[ $fail -eq 0 ] || { echo "La marca quedó incompleta: revisá si RustDesk movió estas líneas."; exit 1; }

echo "Marca Liana aplicada: servidor $HOST"
