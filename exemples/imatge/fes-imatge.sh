#!/usr/bin/env bash
# Fabrica un Ubuntu petit que arrenca per xarxa: nucli, initrd i arrel comprimida (squashfs).
# Ús: sudo ./fes-imatge.sh [carpeta de sortida]     (per defecte, /srv/netboot/www/ubuntu)
# Per a ordinadors de veritat:  sudo NUCLI=linux-image-generic ./fes-imatge.sh
set -euo pipefail
SORTIDA=${1:-/srv/netboot/www/ubuntu}
VERSIO=${VERSIO:-resolute}                       # Ubuntu 26.04
NUCLI=${NUCLI:-linux-image-virtual}              # prou per a màquines virtuals
MIRALL=${MIRALL:-http://archive.ubuntu.com/ubuntu}
CLAU_SSH=${CLAU_SSH:-}                           # fitxer amb la clau pública que podrà entrar
[ "$(id -u)" -eq 0 ] || { echo "Cal ser root (sudo)"; exit 1; }

FEINA=$(mktemp -d /var/tmp/imatge.XXXXXX)
ARREL=$FEINA/arrel
neteja() { umount -q "$ARREL/proc" "$ARREL/sys" "$ARREL/dev" 2>/dev/null || true; rm -rf --one-file-system "${FEINA:?}"; }
trap neteja EXIT

echo "== 1. Sistema base (debootstrap $VERSIO)"
GUIO=/usr/share/debootstrap/scripts/$VERSIO
[ -e "$GUIO" ] || GUIO=/usr/share/debootstrap/scripts/gutsy   # el genèric de totes les versions d'Ubuntu
debootstrap --variant=minbase --components=main,universe \
  --include=systemd,systemd-sysv,systemd-resolved,udev,dbus,iproute2,iputils-ping,kmod,openssh-server,ca-certificates,curl \
  "$VERSIO" "$ARREL" "$MIRALL" "$GUIO" > "$FEINA/debootstrap.log"
echo "deb $MIRALL $VERSIO-updates main universe
deb http://security.ubuntu.com/ubuntu $VERSIO-security main universe" >> "$ARREL/etc/apt/sources.list"

echo "== 2. Nucli i initrd amb suport de xarxa"
mount -t proc proc "$ARREL/proc"; mount -t sysfs sys "$ARREL/sys"; mount --bind /dev "$ARREL/dev"
cp /etc/resolv.conf "$FEINA/resolv.bak"; rm -f "$ARREL/etc/resolv.conf"; cp "$FEINA/resolv.bak" "$ARREL/etc/resolv.conf"
dins() { DEBIAN_FRONTEND=noninteractive chroot "$ARREL" "$@"; }
dins apt-get -q update > "$FEINA/apt.log"
dins apt-get -q -y dist-upgrade >> "$FEINA/apt.log" 2>&1
dins apt-get -q -y install --no-install-recommends "$NUCLI" dracut dracut-network dracut-live \
  squashfs-tools dmsetup nfs-common open-iscsi >> "$FEINA/apt.log" 2>&1 || { tail -20 "$FEINA/apt.log"; exit 1; }
KVER=$(basename "$(find "$ARREL/lib/modules" -mindepth 1 -maxdepth 1 -type d | sort -V | tail -1)")
# --no-hostonly: que serveixi per a qualsevol equip, no per al que fabrica la imatge.
dins dracut --force --no-hostonly --kver "$KVER" \
  --add "network livenet nfs iscsi" /boot/initrd-xarxa.img > "$FEINA/dracut.log" 2>&1 || { tail -20 "$FEINA/dracut.log"; exit 1; }

echo "== 3. Configuració: res de secret, res d'únic"
echo aula > "$ARREL/etc/hostname"
printf '[Match]\nType=ether\n[Network]\nDHCP=yes\nKeepConfiguration=yes\n' > "$ARREL/etc/systemd/network/10-xarxa.network"
dins systemctl -q enable systemd-networkd systemd-resolved
rm -f "$ARREL/etc/resolv.conf"; ln -s ../run/systemd/resolve/stub-resolv.conf "$ARREL/etc/resolv.conf"
rm -f "${ARREL:?}"/etc/ssh/ssh_host_*            # cada client se'n fa unes de noves en arrencar
: > "$ARREL/etc/machine-id"
mkdir -p "$ARREL/etc/systemd/system/ssh.service.d"
printf '[Service]\nExecStartPre=\nExecStartPre=/usr/bin/ssh-keygen -A\nExecStartPre=/usr/sbin/sshd -t\n' \
  > "$ARREL/etc/systemd/system/ssh.service.d/claus.conf"
dins passwd -q -l root
if [ -n "$CLAU_SSH" ]; then
  install -d -m 700 "$ARREL/root/.ssh"; install -m 600 "$CLAU_SSH" "$ARREL/root/.ssh/authorized_keys"
fi
cat > "$ARREL/usr/local/sbin/on-soc" <<'FI'
#!/bin/sh
# Diu d'on ve el sistema i quanta memòria gasta.
echo "== ON-SOC nucli=$(uname -r) arrel=$(findmnt -no FSTYPE /) font=$(findmnt -no SOURCE /)"
[ -d /sys/firmware/efi ] && echo "== ON-SOC microprogramari=UEFI" || echo "== ON-SOC microprogramari=BIOS"
awk '/MemTotal|MemAvailable/{printf "== ON-SOC %s %d MB\n",$1,$2/1024}' /proc/meminfo
echo "== ON-SOC FET"
FI
chmod 755 "$ARREL/usr/local/sbin/on-soc"
cat > "$ARREL/etc/systemd/system/on-soc.service" <<'FI'
[Unit]
Description=Mostra d'on ha arrencat
After=multi-user.target
[Service]
Type=oneshot
ExecStart=/usr/local/sbin/on-soc
StandardOutput=journal+console
[Install]
WantedBy=multi-user.target
FI
dins systemctl -q enable on-soc
dins apt-get -q clean; rm -rf "${ARREL:?}"/var/lib/apt/lists/*

echo "== 4. Empaquetar"
umount "$ARREL/proc" "$ARREL/sys" "$ARREL/dev"
mkdir -p "$SORTIDA"
install -m 644 "$ARREL/boot/vmlinuz-$KVER" "$SORTIDA/vmlinuz"
install -m 644 "$ARREL/boot/initrd-xarxa.img" "$SORTIDA/initrd.img"
rm -f "$SORTIDA/arrel.squashfs"
mksquashfs "$ARREL" "$SORTIDA/arrel.squashfs" -comp zstd -Xcompression-level 15 -noappend -quiet -no-progress \
  -e boot
( cd "$SORTIDA" && sha256sum vmlinuz initrd.img arrel.squashfs > SHA256SUMS )
ls -lh "$SORTIDA"
