# L11 · Plataformes i casos especials

!!! abstract "En 1 minut"
    Ara que saps què hi ha a sota, pots triar una eina feta. Totes són els mateixos quatre passos amb una web a sobre. I hi ha uns quants casos (ARM, Wi-Fi, IPv6, servidors amb BMC) que convé saber que existeixen.

## Eines fetes

| Eina | Per a què | El 2026 |
| --- | --- | --- |
| **netboot.xyz** | Un menú amb desenes d'instal·ladors i eines de rescat, d'internet | Viu (3.0.3, agost). Còmode; confies en ells |
| **FOG** | Clonar i inventariar aules | **1.6.0** des de tardor, i 1.6.1. Pujar des de la 1.5 **no té marxa enrere**: còpia abans |
| **LTSP** | Aules Linux sense disc | Als repositoris d'Ubuntu i Debian, però la versió és de 2023. Per provar abans de confiar-hi |
| **Clonezilla / DRBL** | Clonar sense servidor fix, o amb | Viu |
| **MAAS** | Tractar servidors físics com un núvol | De Canonical |
| **Foreman**, **Tinkerbell**, **OpenStack Ironic** | Centres de dades | Vius. Massa per a una aula |
| **iVentoy** | Arrossegar ISO i arrencar-les | Fàcil, però de **codi tancat**. El 2025 es va descobrir que posava un certificat arrel i un controlador propis a l'instal·lador de Windows |

!!! question "Què mirar abans de triar-ne una"
    Qui signa el que executa? D'on ho baixa? Què passa si el projecte s'atura? iVentoy és un bon cas per discutir a classe: l'autor va explicar que només afectava l'entorn temporal d'instal·lació. N'hi ha prou?

## Servidors amb BMC

Un servidor amb iLO, iDRAC o Redfish pot muntar una ISO **remota com si fos un DVD** (*virtual media*): sense DHCP, sense TFTP i sense tocar la xarxa. Per a un o dos servidors és **millor que la PXE**. També permet dir «el pròxim cop, arrenca per xarxa, i només una vegada»:

```bash
ipmitool -I lanplus -H 10.0.99.10 -U admin -a chassis bootdev pxe options=efiboot
ipmitool -I lanplus -H 10.0.99.10 -U admin -a power cycle
```

## Engegar-los a distància

*Wake-on-LAN* engega un equip apagat enviant-li la seva MAC setze vegades. `wakeonlan 52:54:00:20:00:a2`. Cal activar-ho a la UEFI, i no té cap autenticació. Amb l'ordre d'arrencada ben posat i l'opció per defecte al disc, tens una aula que pots preparar de nit.

## ARM i Raspberry Pi

- **Servidors i PC ARM amb UEFI:** tot igual. Canvien l'arquitectura (11 per TFTP, 19 per HTTP) i el binari (`arm64-sb/`).
- **Raspberry Pi 4 i 5:** no té UEFI de sèrie. El seu carregador, gravat a la placa, té el mode de xarxa: demana per TFTP uns fitxers concrets (`config.txt`, `kernel8.img`…) dins d'una carpeta amb el seu número de sèrie. L'ordre es canvia amb `BOOT_ORDER`: `2` és la xarxa i `7`, HTTP.
- **Altres plaques:** sovint **U-Boot**, que també entén PXE i, en moltes, `.efi`.

## IPv6

Funciona igual amb altres números: DHCPv6 dona l'adreça completa del fitxer a l'opció **59** (`tftp://[…]/…` o `http://[…]/…`) i el client diu l'arquitectura a la **61**. Si no el fas servir, **desactiva la PXE per IPv6 a la UEFI**: és més superfície d'atac ([L12](l12-defensa.md)) i temps d'espera perdut a cada arrencada.

## Wi-Fi

La PXE clàssica és **només per cable**. Algunes UEFI recents fan HTTP Boot per Wi-Fi, i cal guardar la contrasenya de la xarxa al microprogramari. En una aula: cable. Per a portàtils sense port, comprova que la UEFI reconegui l'adaptador USB d'Ethernet, que no sempre passa.

## Sense tocar la configuració de cap xarxa

Un USB amb **iPXE** (`ipxe.usb`, o `ipxe-x86_64-sb.usb` per a Secure Boot) i un `autoexec.ipxe` a l'arrel arrenca el teu menú encara que el DHCP no en sàpiga res i encara que la targeta no tingui PXE. És la solució més pràctica quan no manes a la xarxa.

## Autoavaluació

??? question "1. Has d'instal·lar un sol servidor a 40 km, amb Redfish. Muntes un servidor PXE?"
    No: *virtual media* amb la ISO.
??? question "2. netboot.xyz descarrega els instal·ladors d'internet. Què necessita que la nostra xarxa de desplegament no té?"
    Sortida a internet. O un mirall intern.
