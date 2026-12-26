# Lab 1 · La primera arrencada

!!! abstract "Objectiu"
    Arrencar un client **BIOS** i un d'**UEFI** des del mateix servidor, tot a la RAM, i explicar cada línia que surt a la pantalla. Temps: 60 minuts (més uns 5 de fabricar la imatge).

## 1. El servidor

1. A `boot01`, comprova la targeta de la xarxa aïllada: `ip -br addr` ha de mostrar `10.20.0.20/24`.
2. Instal·la i fabrica:

    ```bash
    sudo exemples/servidor/installa.sh enp0s8
    [ -e ~/.ssh/id_ed25519 ] || ssh-keygen -t ed25519
    sudo CLAU_SSH=$HOME/.ssh/id_ed25519.pub exemples/imatge/fes-imatge.sh
    ```

3. Comprova-ho **abans** d'engegar cap client:

    ```bash
    curl -s http://10.20.0.20/menu.ipxe | head -3
    curl -sI http://10.20.0.20/ubuntu/arrel.squashfs | head -1     # 200 OK
    ```

## 2. Els clients

Crea dues màquines **sense disc**, amb 2 GB de RAM i la targeta a la xarxa aïllada.

=== "Proxmox"
    BIOS: *SeaBIOS*. UEFI: *OVMF* amb disc EFI i «Pre-Enroll keys» (Secure Boot). A *Options → Boot Order*, només `net0`. Les targetes han de ser al mateix pont que `boot01`.
=== "VirtualBox"
    *Sistema → Ordre d'arrencada → Xarxa*. Per a UEFI, marca «Habilita EFI». Xarxa: *Xarxa interna* `desplegament`.
=== "QEMU, en un Linux"
    ```bash
    sudo exemples/client/prova-client.sh bios <pont>
    sudo exemples/client/prova-client.sh uefi-segur <pont>
    ```
=== "Un ordinador de veritat"
    Cable al commutador de la VLAN aïllada i `F12` (o `F9`, `F10`, `Esc`, segons la marca). Cal la imatge feta amb `NUCLI=linux-image-generic`.

Al menú, tria **Ubuntu, tot a la RAM**.

## 3. Llegeix la pantalla

Omple la taula amb el **teu** resultat:

| Pas (L0) | Client BIOS | Client UEFI |
| --- | --- | --- |
| Adreça rebuda | | |
| Primer fitxer i protocol | | |
| Versió d'iPXE | | |
| D'on surt el nucli | | |
| `arrel=` i `microprogramari=` | | |
| Memòria disponible | | |

!!! note "Si el client és una màquina virtual amb BIOS"
    La seva targeta **ja porta iPXE** a dins. Per tant, salta el primer pas i va directament al menú. En un ordinador de veritat veuràs com abans baixa `undionly.kpxe`.

## 4. La prova de la RAM

1. Entra al client: `ssh root@10.20.0.1xx`.
2. Crea un fitxer: `touch /root/soc-aqui`.
3. **Atura el servidor**: `sudo systemctl stop dnsmasq nginx`. El client, segueix funcionant? Executa-hi un programa que no hagis fet servir abans.
4. Torna a engegar els serveis i **reinicia** el client. On és `/root/soc-aqui`?

## 5. Espatlla-ho

Fes cada canvi, mira què passa i **desfés-lo**:

| Canvi a `/etc/dnsmasq.d/netboot.conf` | Què esperes? | Què ha passat? |
| --- | --- | --- |
| Treu `dhcp-no-override` | | |
| Treu `tag:!ipxe,` de la línia de BIOS i esborra la de `tag:ipxe` | | |
| Treu la línia de l'opció 60 i prova HTTP Boot | | |

## Entrega

La taula de la part 3, les respostes de la 4 i la taula de la 5, amb **una frase** per a cada canvi que digui a quin dels quatre passos afecta.
