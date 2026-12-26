# L1 · DHCP i TFTP

!!! abstract "En 1 minut"
    La PXE és un **DHCP amb dues dades més**: on és el servidor i com es diu el fitxer. El servidor ha de mirar **qui pregunta** abans de respondre, perquè un fitxer de BIOS no serveix per a UEFI. Després, el fitxer arriba per TFTP.

## La conversa

```text
Client (sense disc)                                 boot01
  │  DISCOVER  «vull adreça; soc PXEClient, arquitectura 7»  │
  │ ───────────────────────────────────────────────────────► │
  │  OFFER     «10.20.0.125; servidor 10.20.0.20;            │
  │             fitxer uefi/snponly-shim.efi»                │
  │ ◄─────────────────────────────────────────────────────── │
  │  REQUEST / ACK                                           │
  │ ◄──────────────────────────────────────────────────────► │
  │  TFTP: dona'm uefi/snponly-shim.efi                      │
  │ ───────────────────────────────────────────────────────► │
```

| Opció | Nom | Per a què |
| --- | --- | --- |
| 60 | *vendor class* | El client diu `PXEClient` o `HTTPClient`. **El servidor HTTP Boot l'ha de tornar** |
| 66 i 67 | Servidor i fitxer | El mateix que els camps `siaddr` i `file` de l'antic BOOTP. Compte: **no sempre és igual** |
| 77 | *user class* | iPXE hi posa `iPXE` |
| 93 | Arquitectura | El número de la taula següent |
| 175 | Pròpia d'iPXE | Una altra manera de saber que ja és iPXE qui pregunta |

| Opció 93 | És | Li dones |
| --- | --- | --- |
| 0 | BIOS | `undionly.kpxe`, `lpxelinux.0` |
| 7 i 9 | UEFI de 64 bits, per TFTP | un `.efi` |
| 16 | UEFI de 64 bits, per **HTTP** | una adreça `http://…` |
| 11 i 19 | ARM de 64 bits, per TFTP i per HTTP | un `.efi` d'ARM |

## Munta `boot01`

```bash
git clone https://github.com/diegogonzalez48/NetBoot-Segur && cd NetBoot-Segur
sudo exemples/servidor/installa.sh enp0s8        # la targeta de la xarxa aïllada, amb 10.20.0.20/24
```

L'instal·lador comprova primer que no hi hagi cap altre DHCP, baixa iPXE amb la versió i l'empremta fixades, i engega aquesta configuració:

```ini title="exemples/servidor/dnsmasq.conf"
--8<-- "exemples/servidor/dnsmasq.conf"
```

Llegeix-la amb les dues preguntes al cap: **qui ho demana** i **què se li dona**. Les etiquetes (`tag:bios`, `tag:!ipxe`) fan la feina.

!!! warning "El parany del camp i l'opció"
    El nom del fitxer pot viatjar al **camp `file`** del paquet o a l'**opció 67**. dnsmasq, per estalviar espai, el posa només a l'opció si el client l'accepta. El microprogramari llegeix qualsevol dels dos i baixa el shim bé, però
    després **el shim només mira el camp**, el troba buit i busca `ipxe.efi` a l'arrel en lloc de `uefi/snponly.efi`:

    ```text
    NBP filename is uefi/snponly-shim.efi
    NBP file downloaded successfully.
    Fetching Netboot Image ipxe.efi
    Unable to fetch TFTP image: Not Found
    ```

    Vam perdre-hi una bona estona. S'arregla amb una línia: `dhcp-no-override`. Kea ja ho fa bé si fas servir `boot-file-name` a la classe i no com a opció.

## Per què TFTP només per començar

TFTP envia un paquet i **espera la confirmació** abans d'enviar el següent. Mesurat al laboratori, amb un fitxer de 17 MB i sense cap retard de xarxa:

| Protocol | Temps |
| --- | --- |
| TFTP, blocs de 512 bytes (l'original) | 1,10 s |
| TFTP, blocs de 1.428 bytes | 0,40 s |
| HTTP | 0,004 s |

I el laboratori és el millor cas. Cada bloc costa una anada i tornada: l'`initrd` del curs (74 MB) són uns 52.000 blocs, que amb només **1 ms** de retard sumen **52 segons** d'esperar. Per això el TFTP dona el primer fitxer, menys d'1 MB, i la resta
va per HTTP.

!!! danger "TFTP no té contrasenya ni xifratge"
    Qui sigui a la xarxa pot llegir-ho tot. `tftp-secure` fa que només es serveixin els fitxers de l'usuari `dnsmasq`, i `tftp-root` ha de ser una carpeta que **només** tingui carregadors.

## Prova-ho

```bash
sudo tcpdump -ni enp0s8 -v 'port 67 or port 68 or port 69'     # engega un client i mira la conversa
sudo journalctl -u dnsmasq -f                                  # log-dhcp escriu les etiquetes de cada client
```

Busca al registre la línia `tags:`: diu amb quines etiquetes ha classificat el client. Nou de cada deu problemes es veuen aquí.

## Autoavaluació

??? question "1. Un client BIOS rep `snponly.efi`. Què passa?"
    El baixa i no el sap executar. L'opció 93 val 0 i algú no l'ha mirada.
??? question "2. El TFTP va per un port o per molts?"
    La petició va al 69/UDP, però la resposta surt d'un **port qualsevol**. Per això els tallafocs sense seguiment de TFTP el trenquen, i HTTP no.
??? question "3. Per què la configuració no reparteix cap passarel·la?"
    La xarxa de desplegament no té sortida. Un client que no pot sortir tampoc no pot baixar res d'un lloc que no controles.
