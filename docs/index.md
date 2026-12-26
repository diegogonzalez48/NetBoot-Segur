# Arrencada per xarxa segura

Trenta ordinadors sense cap disc que en un minut tenen el mateix sistema, net i idèntic. Des de la PXE de sempre fins a un sistema sencer signat dins d'un sol fitxer. CFGS ASIX, perfil professional en ciberseguretat. Curs 2026-27.

!!! abstract "En 1 minut"
    Arrencar per xarxa són **quatre preguntes**: qui em dona l'adreça, quin carregador baixo, d'on trec el nucli i **on viu el sistema**. Totes les tecnologies del curs (PXE, iPXE, GRUB, HTTP Boot, NFS, iSCSI, UKI…) només
    són respostes diferents a una d'aquestes preguntes. Muntes un servidor, `boot01`, i les proves gairebé totes amb **BIOS i UEFI**.

## La sorpresa del curs

A les proves vam activar **Secure Boot** amb les claus de Microsoft, com un ordinador acabat de comprar, i vam manipular el que hi havia al servidor:

| Què vam manipular | Com arrencava | Resultat amb Secure Boot activat |
| --- | --- | --- |
| L'`initrd` (el primer sistema que s'executa) | iPXE signat + nucli signat | **Arrenca igual**, amb el canvi a dins i cap avís |
| Un sol byte del sistema | Tot dins d'una UKI signada amb clau pròpia | **No arrenca** |

Secure Boot comprova el carregador i el nucli. **L'`initrd`, la línia d'ordres i l'arrel del sistema, no.** Ho faràs al [lab 2](labs/lab2-intrus.md) i ho arreglaràs a la [L9](l09-uki.md).

## Ruta d'aprenentatge

| Bloc | Lliçó | Aprendràs a… | Temps |
| --- | --- | --- | --- |
| 1 · Entendre-ho | [L0 · El mapa](l00-mapa.md) | Situar qualsevol variant en quatre preguntes | 45 min |
| | [L1 · DHCP i TFTP](l01-dhcp-tftp.md) | Muntar `boot01` i llegir la conversa d'arrencada | 90 min |
| | [L2 · Conviure amb un altre DHCP](l02-conviure.md) | ProxyDHCP, relay i Kea | 60 min |
| 2 · Els carregadors | [L3 · Els clàssics](l03-classics.md) | PXELINUX i GRUB | 45 min |
| | [L4 · iPXE](l04-ipxe.md) | Menús, guions i el bucle infinit | 90 min |
| | [L5 · HTTP Boot](l05-http.md) | Arrencar sense TFTP, i amb HTTPS | 60 min |
| | [L6 · Secure Boot](l06-secure-boot.md) | Entendre la cadena de signatures i on s'acaba | 75 min |
| 3 · On viu el sistema | [L7 · Tot a la RAM](l07-ram.md) | Fabricar la imatge i calcular la memòria | 90 min |
| | [L8 · Discos remots](l08-remot.md) | NFS i iSCSI: menys RAM, més dependència | 75 min |
| | [L9 · Un sol fitxer signat](l09-uki.md) | Tancar el forat de Secure Boot | 60 min |
| 4 · Fer-ho servir | [L10 · Instal·lar per xarxa](l10-installar.md) | Ubuntu, Debian, AlmaLinux i Windows sense esborrar cap disc per error | 75 min |
| | [L11 · Plataformes i casos especials](l11-plataformes.md) | FOG, LTSP, MAAS, netboot.xyz, ARM, Wi-Fi, IPv6, BMC | 45 min |
| | [L12 · Defensar-ho](l12-defensa.md) | Què pot fer un veí de xarxa i com s'atura | 60 min |
| 5 · Laboratoris | [Lab 1 · La primera arrencada](labs/lab1-primera.md) | Arrencar un client BIOS i un d'UEFI | 60 min |
| | [Lab 2 · L'intrús](labs/lab2-intrus.md) | Manipular la teva pròpia imatge | 90 min |
| | [Lab 3 · El servidor heretat](labs/lab3-heretat.md) | Trobar deu errors en un servidor que «funciona» | 90 min |
| | [Lab 4 · L'aula sense discos](labs/lab4-aula.md) | Muntar una aula sencera i defensar-ne el disseny | 3 h |

Unes **21 hores**. Curs curt, de 6 hores: L0, L1, L4, L7 i lab 1.

## Què necessites

| Màquina | Sistema | Memòria | Adreça | Fa de |
| --- | --- | --- | --- | --- |
| `boot01` | Ubuntu Server 26.04 | 2 GB | 10.20.0.20 | DHCP, TFTP i HTTP d'arrencada |
| Clients | Cap: ni disc ni sistema | **2 GB** (la UKI, 3 GB) | Per DHCP, .100–.199 | Els ordinadors de l'aula |

- `boot01` té **dues targetes**: una amb internet, per instal·lar, i una altra a la xarxa aïllada de desplegament, 10.20.0.0/24.
- Aquesta xarxa és la mateixa del `fog01` (.10) de 0371. **No poden repartir adreces tots dos alhora**: atura el DHCP d'un.
- Els clients poden ser màquines virtuals (Proxmox, VirtualBox, QEMU) o ordinadors de veritat.

!!! danger "Mai a la xarxa del centre"
    Un DHCP de més deixa sense xarxa els altres, i un menú d'instal·lació mal fet pot **esborrar els discos** de qui arrenqui per xarxa. Treballa en una VLAN o xarxa interna **sense cap enllaç** amb la del centre.
    L'instal·lador del curs s'atura si detecta un altre DHCP.

## Versions de referència (desembre de 2026)

| Component | Versió | Nota |
| --- | --- | --- |
| **iPXE** | 2.0.0 (6/3/2026) | La primera amb binaris oficials signats per a Secure Boot |
| Shim d'iPXE | 16.1 | Cal el del seu propi repositori: vegeu la [L6](l06-secure-boot.md) |
| dnsmasq · Kea | 2.92 · 3.0 | Els d'Ubuntu 26.04 |
| Client | Ubuntu 26.04, dracut 110 | L'`initrd` ja no és `initramfs-tools` |

!!! note "Llicència i autoria"
    Material docent de Diego González (curs 2026-27), amb llicència [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/deed.ca). Les marques són dels seus propietaris; aquest curs no hi té cap relació.
