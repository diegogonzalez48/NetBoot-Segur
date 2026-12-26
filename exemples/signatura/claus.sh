#!/usr/bin/env bash
# Crea la clau pròpia de Secure Boot. La privada (aula.key) no surt mai d'aquest equip ni va a cap repositori.
set -euo pipefail
CLAUS=${CLAUS:-/root/claus-sb}
umask 077; mkdir -p "$CLAUS"
[ -e "$CLAUS/aula.key" ] && { echo "Ja existeix $CLAUS/aula.key: no la sobreescric"; exit 1; }
openssl req -new -x509 -newkey rsa:2048 -nodes -sha256 -days 1460 \
  -subj "/CN=empresa.lab arrencada 2026/" -addext "extendedKeyUsage=codeSigning" \
  -keyout "$CLAUS/aula.key" -out "$CLAUS/aula.crt" 2>/dev/null
openssl x509 -in "$CLAUS/aula.crt" -outform DER -out "$CLAUS/aula.cer"   # el que s'importa a la UEFI (db)
echo "Clau creada a $CLAUS (caduca el $(openssl x509 -in "$CLAUS/aula.crt" -noout -enddate | cut -d= -f2))"
