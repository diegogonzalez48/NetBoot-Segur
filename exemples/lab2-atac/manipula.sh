#!/usr/bin/env bash
# LAB 2. Afegeix un avís de text a l'initrd, com podria fer qui controlés el servidor web.
# Linux accepta diversos arxius cpio enganxats: no cal refer res ni tenir cap clau.
set -euo pipefail
[ -e /etc/netboot/laboratori ] || { echo "Només en un laboratori: cal que existeixi /etc/netboot/laboratori"; exit 1; }
IMATGE=${1:-/srv/netboot/www/ubuntu}
FEINA=$(mktemp -d /var/tmp/manipula.XXXXXX); trap 'rm -rf "${FEINA:?}"' EXIT
[ -e "$IMATGE/initrd.bo" ] || cp "$IMATGE/initrd.img" "$IMATGE/initrd.bo"
GANXO=var/lib/dracut/hooks/pre-pivot/99-avis.sh
mkdir -p "$FEINA/x/$(dirname $GANXO)"
cat > "$FEINA/x/$GANXO" <<'FI'
#!/bin/sh
echo "== MANIPULAT: aquest sistema no es el que vas preparar" > /dev/console
FI
chmod 755 "$FEINA/x/$GANXO"
cp "$IMATGE/initrd.bo" "$FEINA/initrd"
truncate -s %4 "$FEINA/initrd"                 # el nucli només veu el segon arxiu si comença en un múltiple de 4
( cd "$FEINA/x" && echo $GANXO | cpio -o -H newc --quiet ) >> "$FEINA/initrd"
install -m 644 "$FEINA/initrd" "$IMATGE/initrd.img"
echo "Fet. Per desfer-ho: mv $IMATGE/initrd.bo $IMATGE/initrd.img"
