#!/usr/bin/env bash
# Un sol fitxer .efi signat amb TOT a dins: nucli, initrd, línia d'ordres i sistema sencer.
# La UEFI en comprova la signatura abans d'executar res: si algú canvia un sol byte, no arrenca.
# Ús: sudo ./fes-uki.sh [carpeta de la imatge] [sortida.efi]
set -euo pipefail
IMATGE=${1:-/srv/netboot/www/ubuntu}
SORTIDA=${2:-/srv/netboot/www/aula.efi}
CLAUS=${CLAUS:-/root/claus-sb}
FEINA=$(mktemp -d /var/tmp/uki.XXXXXX); trap 'rm -rf "${FEINA:?}"' EXIT
( cd "$IMATGE" && sha256sum --quiet -c SHA256SUMS )          # res de signar una imatge espatllada

# El sistema viatja dins d'un segon initrd. dracut el troba com a /arrel.img.
ln "$IMATGE/arrel.squashfs" "$FEINA/arrel.img" 2>/dev/null || cp "$IMATGE/arrel.squashfs" "$FEINA/arrel.img"
( cd "$FEINA" && echo arrel.img | cpio -o -H newc --quiet > arrel.cpio )

ukify build --linux "$IMATGE/vmlinuz" --initrd "$IMATGE/initrd.img" --initrd "$FEINA/arrel.cpio" \
  --cmdline "root=live:/arrel.img rd.overlay=1 console=tty0 console=ttyS0,115200" \
  --os-release "PRETTY_NAME=Aula per xarxa
ID=aula" \
  --secureboot-private-key "$CLAUS/aula.key" --secureboot-certificate "$CLAUS/aula.crt" \
  --output "$FEINA/aula.efi" > "$FEINA/ukify.log" 2>&1 || { cat "$FEINA/ukify.log"; exit 1; }
sbverify --cert "$CLAUS/aula.crt" "$FEINA/aula.efi" 2>/dev/null
install -m 644 "$FEINA/aula.efi" "$SORTIDA"
ls -lh "$SORTIDA"
