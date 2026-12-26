#!/usr/bin/env bash
# Posa cada carregador al seu lloc. No engega cap servei.
#   /srv/netboot/tftp  el mínim per començar (TFTP)      /srv/netboot/www  tota la resta (HTTP)
set -euo pipefail
AQUI=$(cd "$(dirname "$0")/.." && pwd)
BASE=${BASE:-/srv/netboot}; T=$BASE/tftp; W=$BASE/www
# Versió i empremta fixades: es canvien a mà, juntes, després de provar la versió nova.
IPXE=v2.0.0
IPXE_SHA256=01a526d4cc791fc30362259c609d6c506cc64a7bdff51b9a5eb788354e17eee1
# El shim que ve dins del paquet d'iPXE només té la signatura de Microsoft de 2011. Aquest té la de 2011 i la de 2023.
SHIM_IPXE=ipxe-16.1
SHIM_SHA256=5eecca2780bd49c900565e124516a1bd666ec5e012825f34991b6ba1ef2fa6cf

mkdir -p "$T"/{bios/pxelinux.cfg,uefi,grub} "$W"/{uefi,ubuntu}
TMP=$(mktemp -d); trap 'rm -rf "${TMP:?}"' EXIT
curl -fsSL -o "$TMP/ipxe.tgz" "https://github.com/ipxe/ipxe/releases/download/$IPXE/ipxeboot.tar.gz"
echo "$IPXE_SHA256  $TMP/ipxe.tgz" | sha256sum --quiet -c -
tar xzf "$TMP/ipxe.tgz" -C "$TMP"
curl -fsSL -o "$TMP/shim.efi" "https://github.com/ipxe/shim/releases/download/$SHIM_IPXE/ipxe-shimx64.efi"
echo "$SHIM_SHA256  $TMP/shim.efi" | sha256sum --quiet -c -

# iPXE: undionly per a BIOS; per a UEFI, la parella signada (shim de Microsoft + iPXE).
install -m 644 "$TMP/ipxeboot/x86_64/undionly.kpxe" "$T/bios/"
for d in "$T/uefi" "$W/uefi"; do
  install -m 644 "$TMP"/ipxeboot/x86_64-sb/{ipxe,snponly}.efi "$d/"
  # El shim mira com es diu ell mateix: «snponly-shim.efi» carrega «snponly.efi».
  install -m 644 "$TMP/shim.efi" "$d/ipxe-shim.efi"; install -m 644 "$TMP/shim.efi" "$d/snponly-shim.efi"
done
# PXELINUX (BIOS) i GRUB signat (UEFI): les alternatives clàssiques.
install -m 644 /usr/lib/PXELINUX/lpxelinux.0 /usr/lib/syslinux/modules/bios/ldlinux.c32 "$T/bios/"
SHIM=/usr/lib/shim/shimx64.efi.signed.latest; [ -e "$SHIM" ] || SHIM=/usr/lib/shim/shimx64.efi.signed
install -m 644 "$SHIM" "$T/shimx64.efi"; install -m 644 "$SHIM" "$W/ubuntu/shimx64.efi"
install -m 644 /usr/lib/grub/x86_64-efi-signed/grubnetx64.efi.signed "$T/grubx64.efi"
install -m 644 "$AQUI/menus/pxelinux.cfg-default" "$T/bios/pxelinux.cfg/default"
install -m 644 "$AQUI/menus/grub.cfg" "$T/grub/grub.cfg"
install -m 644 "$AQUI/menus/menu.ipxe" "$W/menu.ipxe"
chown -R dnsmasq "$T"                        # ho demana «tftp-secure»
find "$BASE" -maxdepth 3 -type f -newer "$TMP" | sort
