# L12 · Defensar-ho

!!! abstract "En 1 minut"
    Arrencar per xarxa és demanar «algú em pot dir qui soc i què he d'executar?» **a tota la xarxa**, i creure la primera resposta. La defensa té tres capes: que només pugui respondre qui toca, que el que arriba estigui signat, i que no hi hagi cap secret per robar.

## Què pot fer un veí

| Atac | Què aconsegueix | Què l'atura |
| --- | --- | --- |
| Respondre abans que el teu DHCP | Que els equips executin **el seu** sistema | *DHCP snooping* · VLAN a part · Secure Boot + UKI |
| Posar-se al mig de l'HTTP o del TFTP | Canviar el menú, l'`initrd` o la imatge | HTTPS · UKI |
| Baixar-s'ho tot | Contrasenyes d'imatges i fitxers de respostes | No posar-n'hi |
| Endevinar un disc iSCSI o una carpeta NFS | Llegir o canviar el disc d'un altre | Només lectura · VLAN · un accés per equip |
| Atacar la pila de xarxa de la UEFI | Executar codi abans del sistema | Actualitzar la UEFI · desactivar el que no fas servir |
| Entrar a `boot01` | **Tota l'aula alhora** | Signar en un altre equip · tractar-lo com un controlador de domini |

!!! info "PixieFail (2024)"
    Quarkslab va trobar **nou fallades** a la part de xarxa d'EDK II, el codi que hi ha a sota de moltíssimes UEFI. Diverses s'activen responent a la **PXE per IPv6**, abans que cap sistema operatiu hagi arrencat. Cap antivirus no ho pot veure. Conseqüència pràctica: actualitzar el microprogramari i tancar
    la xarxa a la UEFI dels equips que **no** arrenquen per xarxa.

## La llista

**A la xarxa**

- [ ] VLAN de desplegament a part, sense encaminament cap a la resta.
- [ ] *DHCP snooping* al commutador: només el port de `boot01` pot fer d'oferent. (C037 A4)
- [ ] `boot01` només escolta a la seva targeta, i el tallafocs només obre 67/UDP, 69/UDP i 80 o 443/TCP.

**A `boot01`**

- [ ] `tftp-root` i el web són carpetes **només** amb el que cal; ningú no hi escriu des de la xarxa.
- [ ] Carregadors amb versió i empremta fixades. Res de «baixa l'última».
- [ ] Cap contrasenya, clau privada ni testimoni a menús, imatges o fitxers de respostes.
- [ ] La clau de signar **no** viu aquí. Es signa en un altre equip i es copia el resultat.
- [ ] Registre de qui ha baixat què (`log-dhcp` i el registre d'nginx), i que surti de la màquina.

**Als clients**

- [ ] Secure Boot activat, contrasenya a la UEFI i microprogramari al dia.
- [ ] Ordre d'arrencada: la xarxa primer **només** als equips que ho necessiten.
- [ ] PXE per IPv6 desactivada si no es fa servir.

## Tallafocs de `boot01`

```bash
sudo ufw default deny incoming
sudo ufw allow in on enp0s8 to any port 67 proto udp
sudo ufw allow in on enp0s8 from 10.20.0.0/24 to any port 69 proto udp
sudo ufw allow in on enp0s8 from 10.20.0.0/24 to any port 80 proto tcp
```

La PXE clàssica i el ProxyDHCP també fan servir el **4011/UDP**. Els blocs de TFTP van per ports alts: Linux els segueix si hi ha carregat `nf_conntrack_tftp`; si no, la baixada comença i s'atura.

## Cap secret, i com es fa llavors?

Un client net necessita identitat: entrar al domini, muntar una carpeta, obrir una VPN. Si no pot anar a la imatge:

1. **La posa la persona** quan inicia sessió. El millor cas per a una aula.
2. **L'equip la demana després**, un cop arrencat, amb un servei que comprova qui és.
3. **Al TPM** de l'equip, gravada una vegada.

El que **no** val: «és a la imatge però amagada», «està en base64», «ningú no coneix l'adreça».

## Autoavaluació

??? question "1. Tens *DHCP snooping* i Secure Boot. Un atacant entra a `boot01` i canvia l'`initrd`. Què l'atura?"
    Res. Per això cal la UKI, i la clau en un altre lloc.
??? question "2. Per què convé que la clau de signar no sigui a `boot01`?"
    Perquè `boot01` és el que té més contacte amb la xarxa. Si hi ha la clau, qui hi entri pot signar la seva pròpia imatge.
??? question "3. Quin és el control més barat i més efectiu de tota la llista?"
    La VLAN a part. Sense accés a la xarxa de desplegament no hi ha cap dels atacs de la taula, excepte entrar a `boot01` per una altra banda.
