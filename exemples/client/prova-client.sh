#!/usr/bin/env bash
# Engega un ordinador virtual sense disc que arrenca per xarxa. Sortir: Ctrl+A i després X.
# Ús: sudo ./prova-client.sh bios|uefi|uefi-segur|http|http-segur [pont]   (MEM=2048 per defecte)
# VARS_SEGUR=fitxer.fd fa servir unes claus de Secure Boot diferents de les de Microsoft.
set -euo pipefail
MODE=${1:?bios, uefi, uefi-segur, http o http-segur}; PONT=${2:-br0}; MEM=${MEM:-2048}
OVMF=${OVMF:-/usr/share/OVMF}
VARS=$(mktemp); TAP=t$$
trap 'ip link del "$TAP" 2>/dev/null || true; rm -f "$VARS"' EXIT
ip tuntap add "$TAP" mode tap; ip link set "$TAP" master "$PONT" up
ARGS=(-m "$MEM" -smp 2 -nographic -no-reboot
      -netdev "tap,id=n0,ifname=$TAP,script=no,downscript=no")
[ -w /dev/kvm ] && ARGS+=(-enable-kvm -cpu host) || ARGS+=(-cpu max)
MAC=${MAC:-52:54:00:20:00:$(printf %02x $((RANDOM % 256)))}
case $MODE in
  bios) ARGS+=(-device "virtio-net-pci,netdev=n0,mac=$MAC,bootindex=1") ;;
  uefi|http)
    cp $OVMF/OVMF_VARS_4M.fd "$VARS"
    ARGS+=(-machine q35 -drive "if=pflash,format=raw,readonly=on,file=$OVMF/OVMF_CODE_4M.fd") ;;
  uefi-segur|http-segur)                       # claus de Microsoft posades: com un ordinador de botiga
    cp "${VARS_SEGUR:-$OVMF/OVMF_VARS_4M.ms.fd}" "$VARS"
    ARGS+=(-machine "q35,smm=on" -global "driver=cfi.pflash01,property=secure,value=on"
           -drive "if=pflash,format=raw,readonly=on,file=$OVMF/OVMF_CODE_4M.secboot.fd") ;;
  *) echo "Mode desconegut: $MODE"; exit 1 ;;
esac
if [ "$MODE" != bios ]; then                   # romfile buit: arrenca la UEFI, no l'iPXE de QEMU
  ARGS+=(-drive "if=pflash,format=raw,file=$VARS" -device virtio-rng-pci
         -device "virtio-net-pci,netdev=n0,mac=$MAC,romfile=,bootindex=1")
fi
# Els modes http demanen només HTTP: es treu la PXE clàssica.
case $MODE in http*) ARGS+=(-fw_cfg "name=opt/org.tianocore/IPv4PXESupport,string=n") ;; esac
qemu-system-x86_64 "${ARGS[@]}" ${EXTRA:-}
