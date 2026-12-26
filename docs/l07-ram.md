# L7 · Tot a la RAM

!!! abstract "En 1 minut"
    El client baixa el sistema sencer, comprimit, i el fa servir des de la memòria. Un cop arrencat, **pots apagar el servidor**. En reiniciar, tot torna a estar com el primer dia. Preu: la RAM que ocupa la imatge i esperar la baixada.

## Com funciona

```text
        escriptures ──► tmpfs (RAM)            es perd en apagar
overlay ─┤
        lectures ─────► arrel.squashfs (RAM)   comprimida, només de lectura
```

- **squashfs**: el sistema sencer comprimit en un fitxer. El del curs, un Ubuntu 26.04 mínim amb SSH, fa **209 MB**.
- **overlay**: ho ajunta amb un espai buit per escriure. El sistema es pensa que té un disc normal.
- **initrd**: el primer sistema, de 71 MB, que porta la xarxa a dins, baixa la imatge i la munta.

La línia d'ordres del nucli ho diu tot:

```text
ip=dhcp  root=live:http://10.20.0.20/ubuntu/arrel.squashfs  rd.overlay=1
```

**És igual amb BIOS i amb UEFI**: a partir del nucli, ja no hi ha cap diferència. Sortida real dels dos clients:

```text
== ON-SOC nucli=7.0.0-56-generic arrel=overlay font=LiveOS_rootfs
== ON-SOC microprogramari=BIOS                       == ON-SOC microprogramari=UEFI
== ON-SOC MemTotal: 1961 MB                          == ON-SOC MemTotal: 1955 MB
== ON-SOC MemAvailable: 1504 MB                      == ON-SOC MemAvailable: 1508 MB
```

## Fabrica la imatge

```bash
sudo CLAU_SSH=~/.ssh/id_ed25519.pub exemples/imatge/fes-imatge.sh
# per a ordinadors de veritat, amb tots els controladors:
sudo NUCLI=linux-image-generic CLAU_SSH=~/.ssh/id_ed25519.pub exemples/imatge/fes-imatge.sh
```

Triga uns tres minuts. Quatre decisions del guió que val la pena entendre:

| Decisió | Per què |
| --- | --- |
| `dracut --no-hostonly` | Si no, l'`initrd` només porta els controladors de la màquina que el fabrica |
| S'esborren les claus d'SSH i el `machine-id` | Si no, **trenta equips amb la mateixa identitat** |
| Compte `root` bloquejat, només clau pública | La imatge la pot baixar tothom: **no hi pot haver cap secret** |
| `SHA256SUMS` al costat | Per comprovar-la abans de signar-la a la L9 |

??? note "El guió sencer"
    ```bash title="exemples/imatge/fes-imatge.sh"
    --8<-- "exemples/imatge/fes-imatge.sh"
    ```

## Quanta memòria cal?

Mesurat amb la imatge de 209 MB, arrencant amb BIOS:

| RAM de l'equip | `root=live:http://…` | El mateix amb `rd.live.ram=1` |
| --- | --- | --- |
| 768 MB | ✔ (queden 315 MB lliures) | ✘ |
| 1.280 MB | ✔ | ✘ |
| 1.536 MB | ✔ | ✔ |

!!! warning "L'opció que sembla imprescindible i sobra"
    Molts tutorials posen `rd.live.ram=1` «per carregar-ho a la RAM». Amb una imatge que ve **per HTTP ja hi és**: l'opció en fa **una segona còpia**, i durant uns segons en necessites el doble. Només té sentit quan la imatge és en un USB o en un NFS.

**Regla:** (imatge × 1) + (`initrd` descomprimit) + 512 MB per treballar, i arrodoneix amunt. Per a aquesta imatge, **2 GB**. Un escriptori complet en vol 8.

!!! note "Una excepció estranya"
    Amb exactament 1.024 MB, el nucli va matar processos per falta de memòria **tenint-ne més de la meitat lliure**; amb 768 i amb 1.100, no. No n'hem investigat la causa. Moral: prova amb la RAM exacta dels equips que tens.

## El mateix, amb altres noms

| Sistema | Paràmetre |
| --- | --- |
| Ubuntu 26.04, AlmaLinux, Fedora (**dracut**) | `root=live:http://…/arrel.squashfs` |
| Debian Live i Clonezilla (**live-boot**) | `boot=live fetch=http://…/filesystem.squashfs` |
| ISO d'Ubuntu (**casper**) | `url=http://…/ubuntu.iso` (la ISO **sencera** a la RAM) |
| Alpine | `alpine_repo=… modloop=http://…` |
| Sistemes minúsculs | Tot a dins de l'`initrd`, sense cap arrel a part |

Provat aquí: només el de dracut. Els altres surten de la documentació de cada projecte.

## Autoavaluació

??? question "1. Un alumne crea un fitxer de 900 MB al seu client de 2 GB. On va a parar?"
    A l'overlay, o sigui a la RAM. Pot deixar l'equip sense memòria.
??? question "2. Per què les claus d'SSH del servidor es generen en arrencar?"
    Perquè si fossin a la imatge, les tindrien tots els equips i **qualsevol que la baixi**.
??? question "3. Apagues `boot01` amb trenta clients treballant. Què passa?"
    Als que ja són a la RAM, res. Al laboratori vam desconnectar el servidor, vam buidar la memòria cau i el client va llegir tot `/usr` igual. Però cap equip nou no podrà arrencar.
