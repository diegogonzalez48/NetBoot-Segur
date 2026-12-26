# L10 · Instal·lar per xarxa

!!! abstract "En 1 minut"
    Aquí la xarxa només porta l'**instal·lador**; el sistema acaba al disc. Cada família té el seu fitxer de respostes. Dues regles valen per a totes: **el fitxer de respostes és públic** i **cap menú no ha d'instal·lar per defecte**.

!!! warning "Què hem provat d'aquesta lliçó"
    L'arrencada (carregadors, menús i Secure Boot) sí. Les instal·lacions d'aquesta pàgina **no**: surten de la documentació oficial i s'han d'assajar a l'aula abans de fer-les servir.

## Els quatre fitxers de respostes

| Sistema | Fitxer | Com se li diu on és |
| --- | --- | --- |
| Ubuntu | *autoinstall* (YAML) | `autoinstall ds=nocloud;s=http://…/` |
| Debian | *preseed* | `auto=true priority=critical url=http://…/preseed.cfg` |
| AlmaLinux, RHEL, Fedora | *Kickstart* | `inst.ks=http://…/alma10.ks` |
| Windows | `unattend.xml` | Dins de WinPE |

```yaml title="exemples/autoinstall/user-data"
--8<-- "exemples/autoinstall/user-data"
```

Al costat hi ha d'haver un `meta-data`, encara que sigui buit.

```sh title="exemples/autoinstall/instala.ipxe"
--8<-- "exemples/autoinstall/instala.ipxe"
```

!!! note "Ubuntu demana molta RAM per instal·lar"
    L'instal·lador baixa la **ISO sencera** (uns 2,7 GB) a la memòria. Calcula **uns 6 GB** per a la versió de servidor, encara que el sistema instal·lat funcioni amb 1. A GRUB, el `;` de `ds=nocloud;s=` s'ha d'escriure `\;`; si no, talla l'ordre allà.

## Com s'esborra una aula sencera

1. Un menú amb «Instal·la» per defecte i un compte enrere de 5 segons.
2. Instal·lació sense preguntes i sense confirmar el disc.
3. Un tall de llum. Tots els equips tornen a engegar alhora, amb la xarxa la primera de la llista.

Per això al curs: per defecte, **disc local**; cada instal·lació demana una tecla; i el disc es pregunta sempre. Per a un desplegament massiu, millor **una llista de MAC** que només hi és mentre dura la feina.

## Windows el 2026

**WDS s'acaba.** És el servidor PXE de Windows Server, i el que encara explica molta documentació:

| Data | Què va passar |
| --- | --- |
| 2021 | Instal·lar Windows 11 amb el `boot.wim` del DVD queda desaconsellat |
| 13/1/2026 | Es publica CVE-2026-0386: el `unattend.xml`, amb credencials, es podia llegir sense autenticar-se |
| 14/4/2026 | La instal·lació desatesa amb WDS queda desactivada per defecte |
| 21/9/2026 | Microsoft anuncia que el rol serà obsolet a partir de la propera versió de Windows Server |

A Windows Server 2025 segueix funcionant i té suport, però **no hi construeixis res de nou**. El cas és la mateixa lliçó que la nostra: un fitxer de respostes amb secrets, servit a qui el demani.

| Alternativa | Quan |
| --- | --- |
| **FOG** | Clonar una imatge ja preparada. El que feu a 0371 A5 |
| **iPXE + `wimboot` + WinPE** | Un menú propi que també ha de portar Windows. `wimboot` està signat |
| Configuration Manager, amb el seu servidor PXE sense WDS | Empreses que ja en tenen |
| Windows Autopilot | Equips nous que es configuren sols des del núvol. Sense PXE |

```sh title="exemples/windows/winpe.ipxe"
--8<-- "exemples/windows/winpe.ipxe"
```

WinPE és també **tot a la RAM**: Windows fa anys que ho fa igual que la nostra L7.

??? info "Multidifusió: trenta clons alhora"
    Amb HTTP, trenta equips baixant 20 GB són 600 GB de trànsit. FOG i Clonezilla poden enviar-ho **una sola vegada** per a tots (multidifusió). Necessita un commutador amb *IGMP snooping* ben configurat; sense, ho reben tots els ports. I va a la velocitat de l'equip més lent.

## Autoavaluació

??? question "1. El `user-data` porta la contrasenya xifrada amb SHA-512. És un secret?"
    No. Qualsevol la pot baixar i provar de trencar-la a casa. Millor cap contrasenya i una clau pública d'SSH.
??? question "2. Per què 6 GB per instal·lar un servidor que en fa servir 1?"
    Perquè mentre s'instal·la, la ISO és a la RAM, a més de l'instal·lador.
??? question "3. Tens un servidor WDS amb Windows Server 2025. L'has d'apagar demà?"
    No: té suport. Però planifica'n la substitució, comprova que té les actualitzacions d'abril i **canvia les credencials** que hi havia a l'`unattend.xml`.
