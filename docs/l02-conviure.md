# L2 · Conviure amb un altre DHCP

!!! abstract "En 1 minut"
    A la feina gairebé mai no manes al DHCP. Hi ha tres sortides: que l'administrador hi posi **dues opcions**, posar-hi al costat un **ProxyDHCP** que només parla d'arrencada, o fer arribar les peticions a una altra xarxa amb un **relay**.

| Situació | Solució |
| --- | --- |
| La xarxa és teva | DHCP complet (L1) |
| El DHCP és d'un altre i no el pots tocar | **ProxyDHCP** |
| El DHCP és d'un altre, però t'escolta | Que hi afegeixi classes com les de Kea, a sota |
| Els clients són en una altra VLAN | **Relay** a l'encaminador (0370 A4) |

## ProxyDHCP

El client rep **dues ofertes**: una amb l'adreça (el DHCP de sempre) i una sense adreça però amb «per arrencar, vine aquí» (el teu). Les ajunta.

```ini title="exemples/servidor/dnsmasq-proxy.conf"
--8<-- "exemples/servidor/dnsmasq-proxy.conf"
```

!!! warning "La coma que falta"
    La majoria de receptes acaben l'última línia a `menu.ipxe`. Amb iPXE 2.0 va bé. Amb l'iPXE 1.21 que porten moltes màquines virtuals, el client agafa adreça i diu `Nothing to boot`. La
    manera més curta d'arreglar-ho és dir **explícitament** quin és el servidor, amb les dues comes i l'adreça del final.

!!! danger "«Només afegeix» no vol dir «no molesta»"
    Un ProxyDHCP en una xarxa compartida ofereix arrencada a **tots** els ordinadors. Si algun té la xarxa primer a l'ordre d'arrencada, veurà el teu menú. Demana permís, i que l'opció per defecte sigui sempre el **disc local**.

## Kea

És el DHCP que fas servir a 0375. Les etiquetes de dnsmasq aquí són **classes**:

```json title="exemples/servidor/kea-dhcp4.conf"
--8<-- "exemples/servidor/kea-dhcp4.conf"
```

Provat amb BIOS, UEFI amb Secure Boot i HTTP Boot. A Ubuntu, copia'l a `/etc/kea/kea-dhcp4.conf` i canvia `lan0` per la teva targeta; el TFTP el segueix donant dnsmasq amb `port=0` i cap `dhcp-range`.

## Relay: una altra VLAN

Els missatges de DHCP no travessen l'encaminador. El relay els reenvia i apunta de quina xarxa venen:

```text
interface Vlan20
 ip helper-address 10.20.0.20
```

El TFTP i l'HTTP ja són trànsit normal: cal que **s'arribi** a `boot01` des d'aquella VLAN. (Ordres de Cisco **no provades** en aquest curs; es treballen a 0370.)

## Dues coses de commutador que semblen culpa de la PXE

- **STP:** un port acabat de connectar triga uns 30 segons a deixar passar trànsit, i la PXE ja s'ha cansat d'esperar. Solució: *PortFast* als ports d'usuari, sempre amb *BPDU Guard*.
- **802.1X:** el microprogramari no sap autenticar-se. O els ports de desplegament són a part, o es fa servir autenticació per MAC cap a una VLAN que **només** arribi a `boot01`. (iPXE 2.0 ja té suport de 802.1X, però cal haver-lo baixat abans.)

## Autoavaluació

??? question "1. Dos DHCP complets a la mateixa xarxa. Què rep el client?"
    El que respongui abans: unes vegades un i unes vegades l'altre. És la pitjor avaria, perquè és intermitent.
??? question "2. Quina adreça reparteix un ProxyDHCP?"
    Cap. Per això el `dhcp-range` acaba en `proxy` i no té ni principi ni final.
??? question "3. A Kea, per què la classe `ipxe` va la primera i les altres diuen `not member('ipxe')`?"
    iPXE també envia l'opció 93. Sense això, un iPXE sobre UEFI tornaria a rebre el shim en lloc del menú.
