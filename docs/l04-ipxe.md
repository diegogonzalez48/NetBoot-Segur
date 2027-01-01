# L4 · iPXE

!!! abstract "En 1 minut"
    iPXE és una PXE **que sap programar**: entén HTTP, HTTPS, DNS i iSCSI, té menús, variables i control d'errors. No cal gravar-lo a la targeta: la PXE de sempre el baixa i ell continua. D'això se'n diu *chainloading*.

## La cadena, i el bucle infinit

[![Si el DHCP respon sempre el mateix, iPXE es torna a baixar; si el reconeix, li dona un guió](assets/images/bucle-ipxe.svg){ width="800" loading=lazy }](assets/images/bucle-ipxe.svg)

Quan iPXE demana DHCP, si el servidor respon el mateix que abans, iPXE **es baixa a si mateix**. Al laboratori, sense la condició, es tornava a baixar cada sis segons, sense fi:

```text
Filename: bios/undionly.kpxe
iPXE 2.0.0 -- Open Source Network Boot Firmware
Filename: bios/undionly.kpxe
iPXE 2.0.0 -- Open Source Network Boot Firmware
…
```

Per això a la L1 hi ha `tag:!ipxe` (encara no és iPXE: dona-li iPXE) i `tag:ipxe` (ja ho és: dona-li el menú).

## Quin binari?

| Fitxer | Per a | Controladors |
| --- | --- | --- |
| `undionly.kpxe` | BIOS | Reutilitza els de la targeta. **El que fem servir** |
| `ipxe.pxe` | BIOS | Porta els seus. Prova'l si l'anterior es penja |
| `snponly.efi` | UEFI | Reutilitza els de la UEFI. **El que fem servir per TFTP** |
| `ipxe.efi` | UEFI | Porta els seus. El que fem servir per HTTP |
| `*-shim.efi` | UEFI amb Secure Boot | És el shim: carrega el fitxer del mateix nom sense `-shim` |

## El menú del curs

```sh title="exemples/menus/menu.ipxe"
--8<-- "exemples/menus/menu.ipxe"
```

El que cal veure-hi:

- `|| goto error` després de cada baixada. Sense això, un fitxer que falta deixa l'equip aturat i mut.
- **L'opció per defecte és el disc local.** Un equip que arrenca per xarxa per accident segueix com si res.
- `${platform}`, `${net0/mac}`, `${serial}`, `${product}`: iPXE sap on és. Pots donar un menú diferent a cada equip amb `chain ${base}/equips/${net0/mac:hexhyp}.ipxe || goto inici`.
- `initrd --name initrd.img` i `initrd=initrd.img` van junts: amb UEFI, el nucli busca l'`initrd` **per nom**.

## Tres maneres de donar-li el guió

1. **Per DHCP**, com aquí: `dhcp-boot=tag:ipxe,http://…/menu.ipxe`.
2. **`autoexec.ipxe`**, al costat del binari d'UEFI: iPXE 2.0 el busca tot sol abans de res. Còmode quan **no controles el DHCP**.
3. **Dins del binari**, compilant-lo: `make bin-x86_64-efi/snponly.efi EMBED=menu.ipxe`. Independent del servidor, però perd la signatura oficial: amb Secure Boot no serveix.

## Depurar

```text
Ctrl+B                       entra a la consola mentre surt «Press Ctrl-B»
dhcp && show net0/ip         tinc adreça?
show filename                què m'ha dit el DHCP?
imgfetch http://10.20.0.20/menu.ipxe    hi arribo?
```

Cada error porta una adreça (`https://ipxe.org/2d03e13b`) que explica què ha passat. És la millor documentació d'errors que trobaràs en un carregador.

!!! warning "Límits coneguts d'iPXE 2.0.0 signat"
    - Els binaris signats porten **menys ordres**. `imgverify`, que comprova signatures, no hi és. No comptis amb ell per protegir l'`initrd`.
    - En alguns portàtils antics (comunicat en un ThinkPad X230) es penja després d'`autoexec.ipxe`. La correcció ja és al codi, però no a la versió signada. Alternativa: GRUB signat.

## Autoavaluació

??? question "1. Com sap iPXE si és en un BIOS o en un UEFI?"
    Amb `${platform}`: val `pcbios` o `efi`.
??? question "2. Has compilat un iPXE amb el teu menú a dins. Funciona a tota l'aula menys als portàtils nous. Per què?"
    Tenen Secure Boot activat i el teu binari no està signat per ningú que coneguin.
??? question "3. Un equip mostra el menú una vegada i una altra, sense fi. És el bucle d'aquesta lliçó?"
    No. En aquest bucle **no s'arriba mai al menú**. Si el menú torna, és que l'arrencada falla i salta a `:error`: mira el missatge.
