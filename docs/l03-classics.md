# L3 · Els clàssics: PXELINUX i GRUB

!!! abstract "En 1 minut"
    **PXELINUX** és el carregador de tota la vida: senzill, només per a BIOS, i sense versions noves. **GRUB** serveix per a UEFI i ve **signat** per la distribució: és el camí més curt per tenir Secure Boot sense complicacions.

## PXELINUX

```text title="exemples/menus/pxelinux.cfg-default"
--8<-- "exemples/menus/pxelinux.cfg-default"
```

- Fes servir **`lpxelinux.0`** i no `pxelinux.0`: la «l» vol dir que també entén adreces `http://`.
- Busca la configuració del més concret al més general: `pxelinux.cfg/01-52-54-00-20-00-a2` (MAC), després l'adreça IP en hexadecimal, i al final `default`. Així un sol equip pot tenir el seu menú.
- Necessita `ldlinux.c32` al costat, **de la mateixa versió**. Si no: `Failed to load ldlinux.c32`.

!!! note "Alguna baixada tallada"
    A les nostres proves, una de set arrencades de PXELINUX per HTTP es va aturar a mig `initrd` amb un `Boot failed: press a key to retry`. A la següent va anar bé. Amb iPXE i GRUB no ens ha passat cap vegada.

!!! warning "Té data de caducitat"
    El projecte Syslinux no treu versions noves i no té Secure Boot. Ubuntu 26.04 encara el porta. Aprèn-lo per mantenir el que trobis; per a coses noves, no.

## GRUB signat

La parella ja ve amb el sistema, als paquets `shim-signed` i `grub-efi-amd64-signed`:

```text
UEFI ──(clau de Microsoft)──► shimx64.efi ──(clau de Canonical)──► grubx64.efi ──(clau de Canonical)──► vmlinuz
```

| Fitxer del paquet | Com s'ha de dir al TFTP |
| --- | --- |
| `/usr/lib/shim/shimx64.efi.signed.latest` | `shimx64.efi` |
| `/usr/lib/grub/x86_64-efi-signed/grubnetx64.efi.signed` | **`grubx64.efi`** (el shim busca aquest nom) |
| La teva configuració | `grub/grub.cfg` |

```text title="exemples/menus/grub.cfg"
--8<-- "exemples/menus/grub.cfg"
```

`(http,10.20.0.20)` fa que GRUB baixi el nucli per HTTP encara que ell hagi arribat per TFTP. No és `grubx64.efi.signed`, que és per a discos: el de xarxa és **`grubnetx64`**.

Per provar-los, canvia el fitxer que dona el DHCP:

```ini
dhcp-boot=tag:uefi,shimx64.efi
dhcp-boot=tag:ipxe,bios/lpxelinux.0
```

## GRUB o iPXE?

| | GRUB signat | iPXE signat |
| --- | --- | --- |
| D'on surt | De la distribució, amb actualitzacions | Es baixa a part |
| Nuclis que arrenca amb Secure Boot | Els de la **mateixa** distribució | Els de qualsevol, afegint-ne el shim |
| Guions, formularis, variables | Bàsics | Molt més complets |
| iSCSI | No | Sí |
| Arrenca Windows (WinPE) | No de manera pràctica | Sí, amb `wimboot` |

**Regla pràctica:** una sola distribució i un menú de tres línies, GRUB. Qualsevol altra cosa, iPXE.

## Autoavaluació

??? question "1. Un equip UEFI amb Secure Boot rep `lpxelinux.0`. Quants motius hi ha perquè no arrenqui?"
    Dos: és un programa de BIOS i no està signat.
??? question "2. Vols arrencar AlmaLinux amb el shim i el GRUB d'Ubuntu, amb Secure Boot. Funciona?"
    No. Aquell shim només confia en la clau de Canonical. Cal el shim i el GRUB d'AlmaLinux, o iPXE amb l'ordre `shim`.
