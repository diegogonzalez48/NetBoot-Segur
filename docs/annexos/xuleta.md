# A · Full de referència

## Opcions de DHCP

| Opció | Contingut | Qui l'envia |
| --- | --- | --- |
| 60 | `PXEClient` / `HTTPClient` | Client; per a HTTP Boot, **també el servidor** |
| 66 / 67 | Servidor / fitxer | Servidor |
| 77 | `iPXE` | Client iPXE |
| 93 | Arquitectura | Client |
| 97 | Identificador únic de l'equip (UUID) | Client |
| 175 | Pròpies d'iPXE | iPXE |
| IPv6: 59 / 61 | Adreça del fitxer / arquitectura | Servidor / client |

**Opció 93:** 0 BIOS · 6 UEFI de 32 bits · 7 i 9 UEFI de 64 · 11 ARM64 · 15 i 16 HTTP de 32 i 64 · 19 HTTP ARM64

## Ports

67 i 68/UDP (DHCP) · 69/UDP (TFTP) · 4011/UDP (PXE i ProxyDHCP) · 80 i 443/TCP · 2049/TCP (NFSv4) · 3260/TCP (iSCSI) · 10809/TCP (NBD)

## iPXE

| Ordre | Fa |
| --- | --- |
| `dhcp` · `ifstat` · `route` | Xarxa: demana, mostra |
| `show net0/mac` · `config` | Variables; totes, en pantalla |
| `chain URL` | Salta a un altre guió o binari |
| `kernel` · `initrd` · `shim` · `boot` | Carrega i arrenca Linux |
| `imgstat` · `imgfree` | Què hi ha carregat · buida |
| `sanhook` · `sanboot` | Connecta · arrenca un disc remot |
| `iseq A B && … || …` | Condició |
| `shell` · `exit` · `reboot` | Consola · torna al microprogramari · reinicia |

## Línia d'ordres del nucli (dracut)

| Paràmetre | Fa |
| --- | --- |
| `ip=dhcp` | Xarxa des de l'`initrd` |
| `root=live:http://…/arrel.squashfs` | Tot a la RAM |
| `root=live:nfs://servidor/ruta/arrel.squashfs` | Imatge per NFS |
| `rd.iscsi.firmware=1 root=LABEL=…` | Disc iSCSI que ha connectat iPXE |
| `rd.overlay=1` | Capa d'escriptura a la RAM (abans, `rd.live.overlay.overlayfs=1`) |
| `rd.shell rd.debug` | Consola si falla, i molt de detall |
| `console=ttyS0,115200` | Sortida per port sèrie: imprescindible per depurar |

## Fitxers del curs

| Què | On |
| --- | --- |
| Arrel del TFTP | `/srv/netboot/tftp` |
| Arrel del web | `/srv/netboot/www` |
| DHCP | `/etc/dnsmasq.d/netboot.conf` |
| Registres | `journalctl -u dnsmasq` · `/var/log/nginx/netboot.log` |
| Claus de signar | `/root/claus-sb` (millor en un altre equip) |
