#!/usr/bin/env bash
# Genera el keystore de SUBIDA (upload key). Guárdalo FUERA del repositorio.
# Uso: bash tools/generar_keystore.sh
set -euo pipefail
KEYSTORE="${1:-$HOME/upload-keystore.jks}"
keytool -genkeypair -v \
  -keystore "$KEYSTORE" \
  -alias upload \
  -keyalg RSA -keysize 2048 -validity 10000 \
  -dname "CN=Tu Nombre, OU=Estudiante, O=Universidad Politecnica de Centro, L=Villahermosa, ST=Tabasco, C=MX"
echo
echo "Keystore creado en: $KEYSTORE"
echo "Base64 para el secret KEYSTORE_BASE64:"
base64 -w0 "$KEYSTORE" 2>/dev/null || base64 -i "$KEYSTORE"
echo
