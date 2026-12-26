# L0 · El mapa

!!! abstract "En 1 minut"
    No hi ha «la» manera d'arrencar per xarxa: hi ha una **cadena de quatre passos**, i a cada pas pots triar. Si saps a quin pas pertany una tecnologia, ja saps amb quines altres combina i amb quines competeix.

## Les quatre preguntes

```text
 1. QUI EM GUIA?          2. QUIN CARREGADOR?       3. D'ON SURT EL NUCLI?     4. ON VIU EL SISTEMA?
 microprogramari          (NBP)                     nucli + initrd             l'arrel (/)
 BIOS o UEFI              ──────────────►           ──────────────►            
 ─────────────►           PXELINUX                  TFTP                       tot a la RAM
 DHCP complet             GRUB                      HTTP / HTTPS               NFS
 ProxyDHCP                iPXE                                                 iSCSI / NBD
 (o res: HTTP Boot        UKI (no en cal cap)                                  disc local (instal·lar)
  amb URL a mà)
```

- **NBP** (*Network Bootstrap Program*) és el primer fitxer que baixa l'ordinador.
- Els passos 1 i 2 depenen de si l'equip és **BIOS o UEFI**. Els passos 3 i 4, gairebé gens: un cop hi ha el nucli, tant és com ha arribat.

## Totes les variants que val la pena conèixer

| Pas | Variant | BIOS | UEFI | Secure Boot | El 2026 |
| --- | --- | --- | --- | --- | --- |
| 1 | DHCP complet amb opcions PXE | ✔ | ✔ | — | El cas normal en una xarxa pròpia |
| 1 | ProxyDHCP | ✔ | ✔ | — | Quan el DHCP no és teu |
| 1 | HTTP Boot | ✘ | ✔ | ✔ | L'hereu de la PXE |
| 2 | PXELINUX | ✔ | ✘ | ✘ | Només per a equips vells |
| 2 | GRUB signat | ✔ | ✔ | ✔ | Sòlid; el que documenta Ubuntu |
| 2 | iPXE | ✔ | ✔ | ✔ des de la 2.0 | El més flexible: **el centre del curs** |
| 2 | UKI | ✘ | ✔ | ✔ | No cal carregador: el nucli ja és un `.efi` |
| 3 | TFTP | ✔ | ✔ | — | Només per al primer fitxer |
| 3 | HTTP(S) | ✔ amb iPXE | ✔ | — | Per a tot el que pesi |
| 4 | Tot a la RAM | ✔ | ✔ | — | Aules, quioscos, rescat, instal·ladors |
| 4 | Imatge per NFS | ✔ | ✔ | — | Equips amb poca RAM |
| 4 | iSCSI, NBD | ✔ | ✔ | — | Quan cal desar canvis |
| 4 | Disc local | ✔ | ✔ | — | La xarxa només fa d'instal·lador |

??? info "Les que queden fora, i per què"
    - **Etherboot, gPXE:** els avantpassats d'iPXE. Si en trobes un, canvia'l.
    - **BOOTP i RARP:** el que hi havia abans del DHCP. La PXE encara en fa servir els camps, i a la [L1](l01-dhcp-tftp.md) veuràs que això porta problemes de veritat.
    - **BINL:** el protocol propi de WDS, el servidor de Microsoft que es retira ([L10](l10-installar.md)).
    - **TFTP multidifusió (MTFTP):** va ser a la PXE original i pràcticament ningú no el fa servir. La multidifusió útil és la de FOG, un pas més endavant.
    - **FCoE, AoE i NVMe sobre xarxa:** mateixa idea que iSCSI, per a centres de dades. Es comenten a la [L8](l08-remot.md).

## Quina trio?

| Necessito… | Combinació |
| --- | --- |
| Una aula idèntica cada dia, sense tocar els discos | iPXE + HTTP + **tot a la RAM** |
| El mateix, i que ningú no pugui canviar la imatge | HTTP Boot + **UKI signada** |
| Equips amb 1 GB de RAM | iPXE + **imatge per NFS** |
| Un disc per a cada equip, que conservi els canvis | iPXE + **iSCSI** |
| Instal·lar trenta Ubuntu iguals | iPXE o GRUB + **autoinstall** |
| Clonar trenta Windows | **FOG** (0371) |
| Un menú de rescat que funcioni a tot arreu | **netboot.xyz** o un USB d'iPXE |

## Autoavaluació

??? question "1. «Vull canviar de PXE a iPXE i d'iSCSI a NFS». Són dos canvis o un?"
    Dos, i independents: el primer és el pas 2 (carregador) i el segon, el pas 4 (on viu el sistema).
??? question "2. Per què HTTP Boot no apareix mai amb BIOS?"
    Perquè és una funció del microprogramari **UEFI**. Amb BIOS el primer fitxer arriba sempre per TFTP; després, iPXE ja pot fer servir HTTP.
??? question "3. Un equip arrenca per xarxa i acaba executant el Windows del disc. Ha arrencat per xarxa?"
    Ha fet els passos 1 i 2 i el menú li ha tornat el control. És el comportament recomanat **per defecte** d'un menú.
