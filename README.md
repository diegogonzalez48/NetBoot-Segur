# Arrencada per xarxa segura

**🌐 Web: <https://diegogonzalez48.github.io/NetBoot-Segur/>**

Totes les maneres raonables d'arrencar un ordinador per xarxa, amb **BIOS i UEFI**: PXE, iPXE, GRUB, HTTP(S) Boot, Secure Boot, tot a la RAM, NFS, iSCSI i UKI signada. CFGS ASIX, perfil professional en ciberseguretat
(material de suport per a 0375, 0371, 0369, 0370, 0374, C037, C038 i 0379).

| Part | Contingut |
| --- | --- |
| [L0–L2](docs/l00-mapa.md) | El mapa de variants, DHCP, TFTP, ProxyDHCP, relay i Kea |
| [L3–L6](docs/l03-classics.md) | PXELINUX, GRUB, iPXE, HTTP Boot i Secure Boot |
| [L7–L9](docs/l07-ram.md) | Tot a la RAM, discos remots i un sol fitxer signat |
| [L10–L12](docs/l10-installar.md) | Instal·lar per xarxa, plataformes i defensa |
| [Labs 1–4](docs/labs/lab1-primera.md) | Primera arrencada, l'intrús, el servidor heretat i l'aula sense discos |

## Els guions

| Carpeta | Què fa |
| --- | --- |
| `exemples/servidor` | `boot01`: instal·lació, dnsmasq (DHCP i ProxyDHCP), Kea i nginx |
| `exemples/menus` | Menús d'iPXE, GRUB i PXELINUX |
| `exemples/imatge` | Fabrica l'Ubuntu que arrenca per xarxa |
| `exemples/signatura` | Clau pròpia i UKI signada amb tot el sistema a dins |
| `exemples/remot` | Un disc iSCSI per equip |
| `exemples/client` | Un client virtual sense disc: BIOS, UEFI, Secure Boot o HTTP |
| `exemples/lab2-atac` | Manipula la pròpia imatge amb un avís inofensiu. Només s'executa si existeix `/etc/netboot/laboratori` |

`exemples/lab3-heretat` està **mal fet a propòsit**: no el facis servir de model.

## Proves

```bash
sudo proves/prova.sh --sí              # totes; Ubuntu d'un sol ús, 6 GB de RAM
sudo proves/prova.sh --sí uefi uki     # només aquestes
```

**Provat el 26/12/2026** amb clients virtuals de QEMU (BIOS SeaBIOS i UEFI OVMF), servidor i client Ubuntu 26.04, a GitHub Actions: les 14 proves. En local, també amb el servidor a Ubuntu 24.04. BIOS amb iPXE i PXELINUX; UEFI amb Secure Boot amb iPXE i
GRUB signats; HTTP i HTTPS Boot; ProxyDHCP; Kea; client viu sense servidor; iSCSI amb BIOS i UEFI; `initrd` manipulat que arrenca amb Secure Boot; UKI signada, alterada i amb altres claus. A mà, a més: imatge per NFS (amb NFS-Ganesha) i la taula de memòria.

**No provat:** cap ordinador de veritat; l'instal·lador `installa.sh` sencer (les peces sí); el servidor NFS del nucli; Proxmox i VirtualBox; les instal·lacions d'Ubuntu,
Debian, AlmaLinux i Windows de la L10; ARM, IPv6, Wi-Fi, multidifusió, FOG i LTSP; importar la clau a la UEFI d'un equip real; el relay de Cisco, i els labs amb alumnat.

## Web i manteniment

Es genera amb [Zensical](https://zensical.org/) i es publica a GitHub Pages amb cada `push` a `main` (Settings → Pages → Source: GitHub Actions).

| Component | Versió | On es canvia |
| --- | --- | --- |
| iPXE | 2.0.0 | `exemples/servidor/fitxers.sh`: versió i empremta, **a mà** |
| Shim d'iPXE | 16.1 | El mateix fitxer, **a mà** |
| Zensical | 0.1.8 (beta, MIT) | Dependabot |

- `exemples.yml`: tota la prova, quan canvien els guions i l'1 de cada mes. `auditoria.yml`: `pip-audit`, ShellCheck i enllaços. Dependabot, cada dilluns.

Els dibuixos són a `docs/assets/images/` i es generen amb `python3 eines/dibuixos/genera.py` (només biblioteca estàndard). No es retoquen a mà.

Contingut: [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/deed.ca).
