# L8 · Discos remots

!!! abstract "En 1 minut"
    En lloc de baixar el sistema, el client el **llegeix a través de la xarxa** mentre treballa. Gasta molta menys RAM i amb iSCSI pot desar canvis. A canvi, si el servidor cau, **cauen tots**.

| | Tot a la RAM | Imatge per NFS | iSCSI |
| --- | --- | --- | --- |
| Memòria (la mateixa imatge) | 768 MB justos | **512 MB, i en queden 354 lliures** | 768 MB, i en queden 418 |
| Desa els canvis | No | No | **Sí** |
| Un mateix disc per a molts equips | Sí | Sí | **No, mai** |
| Si cau el servidor | Segueix | S'atura | S'atura |
| Trànsit | Tot de cop | A mesura que cal | A mesura que cal |

## Imatge comprimida per NFS

La mateixa `arrel.squashfs`, sense baixar-la. Només canvia una paraula del menú:

```sh title="exemples/menus/nfs.ipxe"
--8<-- "exemples/menus/nfs.ipxe"
```

Al servidor, `nfs-kernel-server` i una línia a `/etc/exports`, **només de lectura**:

```text
/srv/netboot/www/ubuntu  10.20.0.0/24(ro,no_subtree_check)
```

!!! warning "Per què no l'arrel descomprimida, com sempre s'ha fet"
    El clàssic `root=nfs4:10.20.0.20:/ubuntu` amb un overlay a sobre ens va fallar: el sistema arrencava i en copiar el primer fitxer deia `Failed to write /etc/machine-id: Remote I/O error`. La imatge comprimida evita el problema, viatja comprimida i és el
    que fa LTSP. (Provat amb el servidor NFS-Ganesha, NFSv4; amb el del nucli **no ho hem provat**.)

## iSCSI: un disc de veritat, però lluny

El servidor ofereix un **disc sencer**. L'equip el veu com `/dev/sda`.

```text
iPXE ──connecta el disc──► deixa les dades a la memòria (iBFT) ──► Linux les llegeix i s'hi torna a connectar
```

```bash
sudo apt install tgt
sudo exemples/remot/iscsi-disc.sh pc01 1       # crea un disc de 2 GB per a pc01 i el publica
```

```sh title="exemples/menus/iscsi.ipxe"
--8<-- "exemples/menus/iscsi.ipxe"
```

El vam arrencar amb BIOS i després amb UEFI, amb **el mateix disc** (`arrel=ext4 font=/dev/sda`). L'`initrd` ha de saber iSCSI: el del curs el porta.

!!! danger "Tres maneres de prendre mal amb iSCSI"
    1. **Dos equips al mateix disc.** Cadascun es pensa que és l'únic. El sistema de fitxers es corromp, segur. Un disc per equip.
    2. **La contrasenya CHAP és al menú**, i el menú el llegeix tothom. Només serveix per no equivocar-se de disc. El que protegeix és la **VLAN**.
    3. **LUN 0.** Amb `tgt` és el controlador, no un disc. L'error que surt (`Could not open SAN device: Input/output error`) no ho diu.

??? info "NBD, NVMe sobre TCP, AoE i FCoE"
    - **NBD** (*network block device*): com iSCSI, però molt més simple. LTSP el feia servir. Sense autenticació seriosa.
    - **NVMe sobre TCP**: el successor d'iSCSI als centres de dades. Alguns servidors ja hi arrenquen directament des de la UEFI.
    - **AoE i FCoE**: discos sobre Ethernet pur, sense IP. iPXE els entén. En una aula, cap raó per triar-los.

## Autoavaluació

??? question "1. Trenta equips amb 1 GB de RAM, sempre el mateix sistema. Què tries?"
    Imatge comprimida per NFS: només de lectura, compartida, i gairebé sense gastar memòria.
??? question "2. Un equip amb iSCSI s'apaga d'una estrebada. Què pot passar?"
    El mateix que amb un disc de veritat: cal revisar el sistema de fitxers en tornar. Amb la RAM o amb NFS de lectura, res.
