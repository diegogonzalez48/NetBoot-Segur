# L6 · Secure Boot

!!! abstract "En 1 minut"
    Amb Secure Boot, la UEFI només executa fitxers `.efi` **signats per algú que coneix**. De fàbrica coneix Microsoft. El **shim** és un programa petit signat per Microsoft que afegeix una altra clau de confiança: la d'Ubuntu, la d'iPXE… Des del març del 2026, iPXE també té el seu.

## La cadena, baula a baula

[![Del firmware al nucli tot és signat; l'initrd, la línia d'ordres i la imatge, no](assets/images/cadena-secure-boot.svg){ width="800" loading=lazy }](assets/images/cadena-secure-boot.svg)

??? note "El mateix esquema, amb tots els detalls"
    ```text
    UEFI (claus de Microsoft)
     └─► snponly-shim.efi      signat per Microsoft          confia en la clau d'iPXE
          └─► snponly.efi      signat per iPXE
               ├─► shimx64.efi (Ubuntu)   signat per Microsoft   confia en la clau de Canonical
               └─► vmlinuz                signat per Canonical   ✔
                    initrd.img            ✘ NINGÚ no el comprova
                    línia d'ordres        ✘ NINGÚ no la comprova
                    arrel.squashfs        ✘ NINGÚ no la comprova
    ```

La línia del menú que fa possible el salt d'iPXE a Ubuntu és aquesta:

```sh
shim ${base}/ubuntu/shimx64.efi
```

iPXE no coneix la clau de Canonical. Demana al shim d'Ubuntu que ho comprovi ell. Per això, durant l'arrencada, surt un missatge que espanta i que **és normal**:

```text
http://10.20.0.20/ubuntu/vmlinuz... ok
Verification failed: Security Policy Violation      ← iPXE no el reconeix
http://10.20.0.20/ubuntu/shimx64.efi... ok          ← el d'Ubuntu, sí
[    0.000000] secureboot: Secure boot enabled
[    0.000000] Kernel is locked down from EFI Secure Boot mode
```

## 2011 o 2023: mira qui ha signat el shim

Els certificats de Microsoft del 2011 van caducar el 2026 i els substitueixen els del 2023. Els equips que ja en tenen els de 2011 **continuen arrencant**; però un equip nou pot sortir de fàbrica **només amb els del 2023**. Ho vam mirar amb `sbverify --list`:

| Shim | Signatura 2011 | Signatura 2023 |
| --- | --- | --- |
| El que ve dins d'`ipxeboot.tar.gz` d'iPXE 2.0.0 | ✔ | ✘ |
| `ipxe-shimx64.efi`, del repositori `ipxe/shim` | ✔ | ✔ |
| `shimx64.efi.signed.latest` d'Ubuntu 26.04 (paquet 1.59+15.8) | ✔ | ✘ |

Per això el guió del curs baixa el shim d'iPXE **a part**. Amb el d'Ubuntu no hi ha tria: en un equip que només tingui els de 2023, cal importar-hi la clau de 2011 o esperar un paquet nou.

```bash
sbverify --list /srv/netboot/tftp/uefi/snponly-shim.efi | grep issuer
mokutil --db | grep -E 'UEFI CA (2011|2023)'          # quines claus té aquest equip
```

## Què no pots fer

- **Compilar el teu iPXE** i esperar que arrenqui. No està signat. Pots signar-lo tu i posar la teva clau a cada equip (com a la L9).
- **Desactivar-lo «de moment»**. És el que fa quasi tothom quan no arrenca, i es queda així per sempre.
- **Carregar controladors sense signar** ni fer servir `kexec` amb nuclis sense signar: el nucli entra en mode bloquejat (*lockdown*).

!!! danger "La lliçó de la lliçó"
    Secure Boot protegeix **contra qui canvia el carregador o el nucli**. Contra qui canvia l'`initrd` al servidor, no. I l'`initrd` s'executa com a `root` abans que res. Si algú et diu «la nostra arrencada per xarxa és segura perquè tenim Secure Boot»,
    pregunta-li qui signa l'`initrd`.

## Autoavaluació

??? question "1. Quants shims intervenen quan iPXE arrenca Ubuntu amb Secure Boot?"
    Dos: el d'iPXE, perquè la UEFI accepti iPXE, i el d'Ubuntu, perquè el nucli d'Ubuntu sigui acceptat.
??? question "2. Un atacant canvia la línia d'ordres del menú i hi afegeix `init=/bin/sh`. Secure Boot ho atura?"
    No. La línia d'ordres no és un `.efi` i no es comprova.
??? question "3. Han caducat els certificats del 2011. L'aula deixarà d'arrencar?"
    No: la UEFI no mira les dates. El problema és per als equips que **no els tenen** i per a les revocacions futures.
