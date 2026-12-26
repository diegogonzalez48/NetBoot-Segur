#!/usr/bin/env bash
# Prova tot el laboratori amb ordinadors virtuals, dins d'una xarxa aïllada d'aquest mateix equip.
# Ús: sudo proves/prova.sh --sí [prova...]     Un Ubuntu d'un sol ús, amb 6 GB de RAM i 10 GB lliures.
set -uo pipefail
[ "${1:-}" = "--sí" ] || { sed -n '2,3p' "$0"; exit 1; }
[ "$(id -u)" -eq 0 ] || { echo "Cal ser root"; exit 1; }
shift; VOLS=("$@")
ARREL=$(cd "$(dirname "$0")/.." && pwd); E=$ARREL/exemples
R=/var/tmp/netboot-prova; B=/srv/netboot; U=/srv/netboot/www/ubuntu
mkdir -p "$R" /etc/netboot; touch /etc/netboot/laboratori; export DEBIAN_FRONTEND=noninteractive
LLARG=${LLARG:-280}                                  # segons per arrencar; sense KVM va lent

if ! [ -e "$R/paquets" ]; then
  apt-get update -q >/dev/null
  apt-get install -y -q qemu-system-x86 ovmf dnsmasq-base nginx-light kea-dhcp4-server tgt pxelinux syslinux-common \
    shim-signed grub-efi-amd64-signed debootstrap squashfs-tools cpio systemd-ukify systemd-boot-efi sbsigntool \
    openssl efitools curl openssh-client iproute2 > "$R/apt.log" 2>&1 || { tail "$R/apt.log"; exit 1; }
  command -v virt-fw-vars >/dev/null || apt-get install -y -q python3-virt-firmware >> "$R/apt.log" 2>&1 \
    || pip install -q --break-system-packages virt-firmware
  systemctl stop nginx tgt kea-dhcp4-server 2>/dev/null    # els engega la prova, dins de la xarxa aïllada
  touch "$R/paquets"
fi
id dnsmasq >/dev/null 2>&1 || useradd -r -M dnsmasq

# Atura un servei pel seu fitxer de PID. Es buida, no s'esborra: cap ordre d'aquí no esborra per nom variable.
atura() { local f=$R/${1:?}.pid; [ -s "$f" ] && kill "$(cat "$f")" 2>/dev/null; : > "$f"; sleep 0.5; }
para() { pkill -f 'qemu-system.*id=n0'; sleep 1; }
neteja() { atura dnsmasq; atura router; atura nginx; atura kea; para; [ -n "${TGT:-}" ] && kill -9 "$TGT"
  ip link del vsrv; ip link del vcli; ip netns del srv; ip netns del cli; ip link del nbseg; } 2>/dev/null
trap neteja EXIT; neteja
S="ip netns exec srv"; C="ip netns exec cli"
ip link add nbseg type bridge; ip link set nbseg up
for n in srv:lan0:20 cli:eth0:50; do IFS=: read -r ns dev h <<<"$n"
  ip netns add "$ns"; ip link add "v$ns" type veth peer name "$dev" netns "$ns"; ip link set "v$ns" master nbseg up
  ip -n "$ns" addr add "10.20.0.$h/24" dev "$dev"; ip -n "$ns" link set "$dev" up; ip -n "$ns" link set lo up; done
sysctl -q -w net.bridge.bridge-nf-call-iptables=0 2>/dev/null || true   # si l'amfitrió té Docker

[ -e "$R/clau" ] || ssh-keygen -q -t ed25519 -N '' -f "$R/clau"
[ -e "$B/www/menu.ipxe" ] || "$E/servidor/fitxers.sh" > /dev/null || exit 1
[ -e "$U/SHA256SUMS" ] || CLAU_SSH=$R/clau.pub "$E/imatge/fes-imatge.sh" "$U" || exit 1
chmod -R a+rX "$B"
# Menú sense espera: tria la RAM. És l'única diferència amb el de les pàgines.
menu_ram() { sed 's/--default disc --timeout 15000/--default ram --timeout 1000/' "$E/menus/menu.ipxe" > "$B/www/menu.ipxe"; }
menu_ram
[ -e "$R/tls.crt" ] || ( cd "$R" || exit 1
  # 3072 bits: la UEFI d'Ubuntu 26.04 (OVMF 2025.11) rebutja els certificats amb RSA de 2048
  openssl req -x509 -newkey rsa:3072 -nodes -days 800 -subj /CN=CA-prova -keyout ca.key -out ca.crt
  openssl req -newkey rsa:3072 -nodes -subj /CN=boot01.empresa.lab -keyout tls.key -out tls.csr
  printf 'subjectAltName=DNS:boot01.empresa.lab,IP:10.20.0.20\nbasicConstraints=CA:FALSE\n' > ext
  openssl x509 -req -in tls.csr -CA ca.crt -CAkey ca.key -CAcreateserial -days 300 -extfile ext -out tls.crt
  cert-to-efi-sig-list ca.crt ca.esl ) >/dev/null 2>&1

cat > "$R/nginx.conf" <<FI
user www-data; pid $R/nginx.pid; error_log $R/nginx.err; events {} http { include $R/lloc.conf;
server { listen 10.20.0.20:443 ssl; ssl_certificate $R/tls.crt; ssl_certificate_key $R/tls.key; root $B/www; } }
FI
sed "s#/var/log/nginx/netboot.log#$R/web.log#" "$E/servidor/nginx-netboot.conf" > "$R/lloc.conf"
$S nginx -c "$R/nginx.conf"
# dhcp <fitxer> [canvi]: engega dnsmasq amb la configuració del curs i, si cal, un canvi per a la prova
dhcp() { atura dnsmasq; atura kea; : > "$R/dnsmasq.log"; sed "${2:-}" "$1" > "$R/dnsmasq.conf"
  $S dnsmasq -u dnsmasq -C "$R/dnsmasq.conf" --log-facility="$R/dnsmasq.log" --pid-file="$R/dnsmasq.pid"; }
D=$E/servidor/dnsmasq.conf

# arrenca <mode> <nom> <segons> <patró>: correcte si el patró surt a la pantalla del client
arrenca() { local t=0; : > "$R/$2.txt"
  setsid "$E/client/prova-client.sh" "$1" nbseg < /dev/null > "$R/$2.txt" 2>&1 &
  while [ $t -lt "$3" ]; do sleep 2; t=$((t+2)); grep -aqE "$4" "$R/$2.txt" && break; done
  [ -n "${NO_ATURIS:-}" ] || para; grep -aqE "$4" "$R/$2.txt"; }
hi_ha() { grep -aqE "$2" "$R/$1.txt"; }
BE=0; MAL=0
prova() { local n=$1 f=$2 i=$SECONDS; if [ ${#VOLS[@]} -gt 0 ] && ! [[ " ${VOLS[*]} " == *" $f "* ]]; then return; fi
  if $f; then BE=$((BE+1)); echo "✔ $n ($((SECONDS-i)) s)"
  else MAL=$((MAL+1)); echo "✘ $n"; cat "$R/$f"*.txt | tr -d '\r' | grep -a . | tail -8 | cut -c1-160; fi; }
FET='ON-SOC FET'; SEGUR='Secure boot enabled'; NUCLI='ubuntu/vmlinuz\.\.\. ok'

bios()      { dhcp "$D"; arrenca bios bios "$LLARG" "$FET" && hi_ha bios 'programari=BIOS'; }
pxelinux()  { dhcp "$D" 's#^dhcp-boot=tag:ipxe,.*#dhcp-boot=tag:ipxe,bios/lpxelinux.0#'
  # De tant en tant PXELINUX talla la baixada per HTTP i diu «Boot failed». Es dona per bo si va al segon intent.
  arrenca bios pxelinux "$LLARG" "$FET|Boot failed: press"; hi_ha pxelinux 'Boot failed: press' && echo "  primer intent tallat" \
    && arrenca bios pxelinux "$LLARG" "$FET"; hi_ha pxelinux "$FET" && hi_ha pxelinux 'PXELINUX 6'; }
uefi()      { dhcp "$D"; arrenca uefi-segur uefi "$LLARG" "$FET" && hi_ha uefi "$SEGUR"; }
grub()      { dhcp "$D" 's#^dhcp-boot=tag:uefi,.*#dhcp-boot=tag:uefi,shimx64.efi#'
  arrenca uefi-segur grub "$LLARG" "$FET" && hi_ha grub "$SEGUR"; }
http()      { dhcp "$D"; arrenca http-segur http "$LLARG" "$FET" && hi_ha http 'URI: http://' && hi_ha http "$SEGUR"; }
carpeta()   { dhcp "$D" '/^dhcp-no-override/d'; arrenca uefi carpeta 60 'start_image\(\) returned Not Found'; }
bucle()     { dhcp "$D" 's/tag:!ipxe,//;/^dhcp-boot=tag:ipxe/d'; arrenca bios bucle 45 'NO-HI-SERA'
  [ "$(grep -ac 'undionly.kpxe\.\.\. ok' "$R/bucle.txt")" -ge 3 ]; }
kea()       { local m; dhcp "$D" '/^dhcp-/d'; mkdir -p /run/kea /var/lib/kea /run/lock/kea
  # Com ho fa el servei: usuari _kea, només els permisos de xarxa, i els noms de fitxer que deixa AppArmor.
  [ -e /etc/kea/kea-dhcp4.conf.abans ] || cp /etc/kea/kea-dhcp4.conf /etc/kea/kea-dhcp4.conf.abans
  install -m 644 "$E/servidor/kea-dhcp4.conf" /etc/kea/kea-dhcp4.conf; chown -R _kea: /run/kea /var/lib/kea /run/lock/kea
  $S setpriv --reuid _kea --regid _kea --clear-groups --inh-caps +net_bind_service,+net_raw \
    --ambient-caps +net_bind_service,+net_raw env KEA_LOCKFILE_DIR=/run/lock/kea \
    kea-dhcp4 -c /etc/kea/kea-dhcp4.conf > "$R/kea.log" 2>&1 & echo $! > "$R/kea.pid"; sleep 3
  for m in bios uefi-segur http-segur; do arrenca $m "kea-$m" 90 "$NUCLI" || { tail -3 "$R/kea.log"; return 1; }; done; atura kea; }
proxy()     { local m r=0; dhcp "$E/servidor/dnsmasq-proxy.conf"
  printf 'port=0\ninterface=eth0\nbind-interfaces\ndhcp-range=10.20.0.100,10.20.0.199,1h\n' > "$R/router.conf"
  $C dnsmasq -C "$R/router.conf" --pid-file="$R/router.pid"
  for m in bios uefi-segur; do arrenca $m "proxy-$m" 90 "$NUCLI" || r=1; done; atura router; return $r; }
https()     { dhcp "$D" 's#tag:!ipxe,http://#tag:!ipxe,https://#'
  arrenca http-segur https-sense 150 'BdsDxe: failed to load Boot.*HTTPv4' || return 1
  EXTRA="-fw_cfg name=etc/edk2/https/cacerts,file=$R/ca.esl" arrenca http-segur https-amb 150 'iPXE 2'; }
manipulat() { dhcp "$D"; "$E/lab2-atac/manipula.sh" "$U" >/dev/null; arrenca uefi-segur manipulat "$LLARG" "$FET"; local r=$?
  mv "$U/initrd.bo" "$U/initrd.img"; [ $r = 0 ] && hi_ha manipulat MANIPULAT && hi_ha manipulat "$SEGUR"; }
uki()       { local d='s#^dhcp-boot=tag:uefihttp,.*#dhcp-boot=tag:uefihttp,http://10.20.0.20/aula.efi#'
  local refus='BdsDxe: failed to (load|start) Boot.*HTTPv4' r; export CLAUS=$R/claus
  [ -e "$CLAUS/aula.key" ] || "$E/signatura/claus.sh" >/dev/null
  "$E/signatura/fes-uki.sh" "$U" "$B/www/aula.efi" > "$R/uki.log" || return 1
  virt-fw-vars --input /usr/share/OVMF/OVMF_VARS_4M.ms.fd --output "$R/vars.fd" \
    --add-db 11111111-2222-3333-4444-555555555555 "$CLAUS/aula.crt" >/dev/null 2>&1
  dhcp "$D" "$d"; export MEM=3072
  VARS_SEGUR=$R/vars.fd arrenca http-segur uki-signada "$LLARG" "$FET" && hi_ha uki-signada "$SEGUR" || return 1
  arrenca http-segur uki-altres-claus 170 "$refus" || return 1
  printf X | dd of="$B/www/aula.efi" bs=1 seek=200000000 conv=notrunc status=none
  VARS_SEGUR=$R/vars.fd arrenca http-segur uki-alterada 170 "$refus"; r=$?; unset MEM; return $r; }
apagat()    { local ip r; dhcp "$D"
  NO_ATURIS=1 MAC=52:54:00:20:00:77 arrenca bios apagat "$LLARG" "$FET" || { para; return 1; }
  ip=$(grep -a 'ACK.*52:54:00:20:00:77' "$R/dnsmasq.log" | tail -1 | grep -oE '10\.20\.0\.[0-9]+' | tail -1)
  ip -n srv link set lan0 down; sleep 1
  r=$($C ssh -i "$R/clau" -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o LogLevel=ERROR "root@$ip" \
    'echo 3 > /proc/sys/vm/drop_caches; find /usr -type f -print0 | xargs -0 cat | wc -c')
  ip -n srv link set lan0 up; para
  echo "  llegits amb el servidor desconnectat: ${r:-0} bytes"; [ "${r:-0}" -gt 100000000 ]; }
iscsi()     { local r=0 m; dhcp "$D"; $S tgtd -f > "$R/tgt.log" 2>&1 & TGT=$!; sleep 2
  $S "$E/remot/iscsi-disc.sh" pc01 1 > "$R/disc.log" 2>&1 || { cat "$R/disc.log"; return 1; }
  cp "$E/menus/iscsi.ipxe" "$B/www/menu.ipxe"
  for m in bios uefi-segur; do
    arrenca $m "iscsi-$m" "$LLARG" "$FET" && hi_ha "iscsi-$m" 'arrel=ext4 font=/dev/sda' || r=1; done; menu_ram; return $r; }

echo "KVM: $([ -w /dev/kvm ] && echo sí || echo no)"
prova "BIOS · iPXE · tot a la RAM" bios
prova "BIOS · PXELINUX · tot a la RAM" pxelinux
prova "UEFI amb Secure Boot · iPXE signat · tot a la RAM" uefi
prova "UEFI amb Secure Boot · GRUB signat · tot a la RAM" grub
prova "UEFI amb Secure Boot · HTTP Boot, sense TFTP" http
prova "HTTPS Boot: sense la CA no arrenca, amb la CA sí" https
prova "Sense «dhcp-no-override», el shim busca a la carpeta equivocada" carpeta
prova "Sense etiqueta per a iPXE, bucle infinit" bucle
prova "Kea en lloc de dnsmasq: BIOS, UEFI i HTTP" kea
prova "ProxyDHCP al costat d'un altre DHCP: BIOS i UEFI" proxy
prova "Client a la RAM que segueix viu sense servidor" apagat
prova "Disc remot per iSCSI amb CHAP: BIOS i UEFI" iscsi
prova "ATAC: initrd manipulat, Secure Boot activat, i arrenca igual" manipulat
prova "DEFENSA: UKI signada arrenca; amb altres claus o alterada, no" uki
echo; echo "Correctes: $BE · Fallades: $MAL"; [ $MAL -eq 0 ]
