# Lab 3 · El servidor heretat

!!! abstract "Objectiu"
    En Pere ha canviat de feina i t'ha deixat el servidor PXE de l'aula 2. «Funciona». Hi ha **deu errors**. Troba'ls, ordena'ls i decideix què fas dilluns al matí. Temps: 90 minuts, sense engegar res.

El DHCP oficial de l'aula és al commutador i reparteix 192.168.150.0/24.

```ini title="dnsmasq.conf"
--8<-- "exemples/lab3-heretat/dnsmasq.conf"
```

```sh title="menu.ipxe"
--8<-- "exemples/lab3-heretat/menu.ipxe"
```

```yaml title="user-data"
--8<-- "exemples/lab3-heretat/user-data"
```

```nginx title="nginx.conf"
--8<-- "exemples/lab3-heretat/nginx.conf"
```

```text title="notes-del-pere.txt"
--8<-- "exemples/lab3-heretat/notes-del-pere.txt"
```

## La feina

| Núm. | Fitxer | Error | Què pot passar | Arranjament | Urgència (1–3) |
| --- | --- | --- | --- | --- | --- |
| 1 | | | | | |
| … | | | | | |

Després respon:

1. Quin error explica **«un equip de l'aula 3 es queda sense internet»**?
2. Quins **dos** expliquen «el tauler de l'aula 1 es va reinstal·lar sol»?
3. Quina credencial has de canviar **avui**, encara que apaguis el servidor?

??? success "Solució"
    | Núm. | Error | Conseqüència | Arranjament |
    | --- | --- | --- | --- |
    | 1 | Un segon DHCP complet, i *authoritative*, a la xarxa del centre | Adreces repetides, equips sense passarel·la | ProxyDHCP o VLAN a part |
    | 2 | `tftp-root=/` | Es pot llegir per TFTP qualsevol fitxer públic del servidor, com `/etc/passwd` | Una carpeta pròpia i `tftp-secure` |
    | 3 | No distingeix quan ja pregunta iPXE | Bucle infinit; el menú no es dona per DHCP | `tag:!ipxe` i `tag:ipxe` |
    | 4 | Falta `dhcp-no-override` amb un shim dins d'una carpeta | El shim busca `ipxe.efi` a l'arrel i no el troba | Afegir-ho |
    | 5 | «Instal·la» per defecte, en 5 segons i sense confirmar | **Esborra discos** | Per defecte, disc local, i confirmació |
    | 6 | Cap `|| goto error` al menú | Si falta un fitxer, segueix amb mitja arrencada | Control d'errors |
    | 7 | Contrasenya de l'administrador del domini al `user-data` | Tothom qui sigui a la xarxa la pot llegir. **Tot el domini** | Treure-la i **canviar-la** |
    | 8 | `listen 80` a totes les targetes i `autoindex on` | Mostra la llista de tot el que hi ha, a qualsevol xarxa | Una sola adreça, `allow`/`deny`, sense llista |
    | 9 | Secure Boot tret de tots els equips | Qualsevol carregador arrenca | Binaris signats, i tornar-lo a activar |
    | 10 | iPXE «l'última versió, quan me'n recordo», sense comprovar | No se sap què s'executa ni d'on ve | Versió i empremta fixades |

    **Preguntes:** 1) l'error 1. 2) L'1 (el servidor respon a tota la xarxa) i el 5 (instal·la sol). 3) La de l'administrador del domini, i la de `professor`: fa anys que es poden llegir.

    **Dilluns:** apagar el DHCP de Pere (`systemctl stop dnsmasq`), canviar la contrasenya del domini i revisar-ne els accessos. Tot el que falta pot esperar a dimarts.

    Si has trobat errors que no són a la llista i els pots justificar, compten: el DHCP dona 12 hores d'arrendament, el servidor DNS de dnsmasq també està obert, tot va per HTTP…

## Entrega

La taula, les tres respostes i el **pla de dilluns** en cinc línies.
