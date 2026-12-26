# Lab 4 · L'aula sense discos

!!! abstract "Objectiu"
    Un institut inventat, l'**Institut Vall Nova**, vol una aula que cada matí estigui neta. Dissenyes la solució, la muntes amb almenys dos clients i **la defenses** davant d'algú que vol trencar-la. Equips de 2 o 3. Temps: 3 hores.

## L'encàrrec

- 24 ordinadors UEFI amb **4 GB de RAM** i sis de vells, només BIOS, amb **1 GB**. Els discos no es toquen: hi ha el Windows d'un altre departament.
- L'alumnat fa pràctiques de xarxa i **pot endollar el seu portàtil** a l'aula.
- El DHCP del centre no es pot modificar.
- El professorat vol poder afegir un programa abans de la classe següent.
- A les 8.00 engeguen **tots alhora**.

## 1. Disseny (60 min)

Una pàgina, amb:

1. Els quatre passos de la [L0](../l00-mapa.md) per a **cada grup** d'ordinadors, i per què.
2. **Càlcul de memòria** per als dos grups.
3. **Càlcul de l'arrencada de les 8.00:** MB per equip × 30, dividit per la velocitat de la targeta del servidor. Quant triga l'últim?
4. On va cada cosa a la xarxa i com conviu amb el DHCP del centre.
5. Quins atacs de la [L12](../l12-defensa.md) queden coberts i **quins accepteu**, amb el motiu.

??? tip "Pista per al càlcul de les 8.00"
    Nucli + `initrd` + imatge del curs: uns 300 MB. Per 30 són 9 GB. Amb una targeta d'1 Gb/s, que mou uns 110 MB/s, surten **uns 80 segons**, si res més no frena. Amb un escriptori de 2 GB: gairebé 10 minuts.
    Opcions: engegar per torns amb Wake-on-LAN, NFS, una targeta més ràpida o dos servidors.

## 2. Muntatge (75 min)

- [ ] Un client UEFI amb Secure Boot **activat** i un client BIOS amb 1 GB, tots dos arrencant des del mateix `boot01`.
- [ ] La imatge porta un programa que la del curs no té (canvia el guió de la L7).
- [ ] L'opció per defecte del menú no toca cap disc.
- [ ] La identitat dels clients no es repeteix: comprova les claus d'SSH i el `machine-id` de dos clients.

## 3. Atac creuat (30 min)

Canvieu d'equip. Teniu un portàtil a **la seva** xarxa aïllada i 30 minuts per respondre, **sense fer caure res**:

1. Què podeu baixar sense contrasenya? Hi ha algun secret?
2. Podeu fer que un client executi una cosa vostra? Expliqueu el camí; si el proveu, feu servir només el guió del lab 2.
3. Què hauria hagut de fer l'altre equip per aturar-vos?

## 4. Defensa (15 min)

Cinc minuts per equip: el disseny, el que ha trobat l'altre equip i **el que canviaríeu**.

## Avaluació (proposta)

| Criteri | Pes |
| --- | --- |
| El disseny respon a l'encàrrec i els càlculs són correctes | 30% |
| Els dos clients arrenquen com toca | 30% |
| Seguretat: riscos coberts i riscos acceptats amb motiu | 25% |
| Documentació i defensa | 15% |

??? note "Per al professorat: una solució raonable"
    - **UEFI de 4 GB:** HTTP Boot + UKI signada, tot a la RAM.
    - **BIOS d'1 GB:** iPXE + imatge per NFS. Sense cap signatura: s'accepta el risc i es compensa amb la VLAN.
    - **Xarxa:** VLAN d'aula amb *DHCP snooping* i ProxyDHCP, o una VLAN pròpia amb DHCP complet si el centre ho permet. El portàtil d'un alumne no ha d'arribar a la VLAN de desplegament; si l'aula és una de sola, els sis vells queden exposats i s'ha de dir.
    - **Afegir un programa:** refer la imatge i la UKI, provar-la en un equip i canviar el fitxer. Uns 10 minuts. Guardar l'anterior per tornar enrere.
    - **Error habitual:** posar 1 GB amb tot a la RAM. A les nostres proves, amb exactament 1.024 MB va fallar.
