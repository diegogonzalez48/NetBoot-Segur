#!/usr/bin/env bash
# Converteix un Ubuntu Server 26.04 en boot01.  Ús: sudo ./installa.sh <interfície de la xarxa de desplegament>
set -euo pipefail
IFACE=${1:?Digues la interfície, per exemple: sudo ./installa.sh enp0s8}
AQUI=$(cd "$(dirname "$0")" && pwd)
[ "$(id -u)" -eq 0 ] || { echo "Cal ser root (sudo)"; exit 1; }
ip -4 -o addr show dev "$IFACE" | grep -q '10\.20\.0\.20/24' || { echo "$IFACE ha de tenir l'adreça 10.20.0.20/24"; exit 1; }

export DEBIAN_FRONTEND=noninteractive
apt-get update -q
apt-get install -y -q nmap curl > /dev/null
echo "== Hi ha algun altre DHCP en aquesta xarxa?"
if nmap --script broadcast-dhcp-discover -e "$IFACE" 2>/dev/null | grep 'Server Identifier' | grep -v '10\.20\.0\.20'; then
  echo "Ja n'hi ha un. M'aturo: aquí toca dnsmasq-proxy.conf (lliçó L2), no un segon DHCP."; exit 1
fi
apt-get install -y -q dnsmasq nginx-light pxelinux syslinux-common shim-signed grub-efi-amd64-signed \
  debootstrap squashfs-tools cpio systemd-ukify systemd-boot-efi sbsigntool openssl
"$AQUI/fitxers.sh"
sed "s/^interface=lan0/interface=$IFACE/" "$AQUI/dnsmasq.conf" > /etc/dnsmasq.d/netboot.conf
install -m 644 "$AQUI/nginx-netboot.conf" /etc/nginx/sites-available/netboot
ln -sf ../sites-available/netboot /etc/nginx/sites-enabled/netboot
rm -f /etc/nginx/sites-enabled/default
dnsmasq --test && nginx -t
systemctl enable -q dnsmasq nginx; systemctl restart dnsmasq nginx
echo "== boot01 a punt. Falta la imatge: sudo $AQUI/../imatge/fes-imatge.sh"
