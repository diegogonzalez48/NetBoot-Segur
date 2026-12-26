#!/usr/bin/env bash
# Crea un disc de xarxa per a un equip i el publica amb tgt.  Ús: sudo ./iscsi-disc.sh pc01 1
set -euo pipefail
NOM=${1:?nom de l\'equip}; TID=${2:?número, diferent per a cada equip}
BASE=${BASE:-/srv/netboot}; DISC=$BASE/iscsi/$NOM.img; CONTRASENYA=${CONTRASENYA:-contrasenya-llarga-1}
FEINA=$(mktemp -d /var/tmp/iscsi.XXXXXX); trap 'rm -rf "${FEINA:?}"' EXIT
mkdir -p "$BASE/iscsi"
if [ ! -e "$DISC" ]; then
  unsquashfs -q -n -d "$FEINA/arrel" "$BASE/www/ubuntu/arrel.squashfs" > /dev/null
  truncate -s 2G "$DISC"; chmod 600 "$DISC"
  mkfs.ext4 -q -L aula-disc -d "$FEINA/arrel" "$DISC"
fi
adm() { tgtadm --lld iscsi "$@"; }
adm --op new  --mode target --tid "$TID" -T "iqn.2026-12.lab.empresa:$NOM"
adm --op new  --mode logicalunit --tid "$TID" --lun 1 -b "$DISC"
adm --op bind --mode target --tid "$TID" -I 10.20.0.0/24
adm --op new  --mode account --user "$NOM" --password "$CONTRASENYA"
adm --op bind --mode account --tid "$TID" --user "$NOM"
echo "Publicat: iqn.2026-12.lab.empresa:$NOM (LUN 1)"
