# L9 · Un sol fitxer signat

!!! abstract "En 1 minut"
    Una **UKI** (*Unified Kernel Image*) és un `.efi` que porta a dins el nucli, l'`initrd` i la línia d'ordres. Com que és **un sol fitxer**, una sola signatura ho cobreix tot. Nosaltres hi posem també el sistema sencer: la UEFI el baixa per HTTP, el comprova i l'executa.

## Tancar el forat

```text
Abans (L6):   shim ✔ → iPXE ✔ → nucli ✔ → initrd ✘ → ordres ✘ → arrel ✘
Ara:          aula.efi ✔  [ nucli + initrd + ordres + arrel sencera ]
```

Desapareixen el TFTP, el menú, el carregador i la contrasenya que no era secreta. Queden un DHCP, un servidor web i **un fitxer de 296 MB**.

## Fes-la

```bash
sudo exemples/signatura/claus.sh        # una vegada: crea la clau pròpia a /root/claus-sb
sudo exemples/signatura/fes-uki.sh      # munta i signa /srv/netboot/www/aula.efi
```

```bash title="exemples/signatura/fes-uki.sh"
--8<-- "exemples/signatura/fes-uki.sh"
```

I al DHCP, l'única línia que canvia:

```ini
dhcp-boot=tag:uefihttp,http://10.20.0.20/aula.efi
```

## Que els equips hi confiïn

Cada equip ha de tenir el teu certificat a la seva llista (`db`):

1. Copia `aula.cer` a un USB amb format FAT.
2. A la UEFI: *Secure Boot → Custom → Key Management → db → Append*.
3. Torna a deixar Secure Boot **activat** i posa **contrasenya a la UEFI**: si qualsevol hi pot entrar, qualsevol pot afegir la seva clau.

No treguis les claus de Microsoft si l'equip també arrenca Windows o té targetes amb microprogramari propi.

??? info "Amb una màquina virtual"
    ```bash
    virt-fw-vars --input /usr/share/OVMF/OVMF_VARS_4M.ms.fd --output vars-aula.fd \
      --add-db $(uuidgen) /root/claus-sb/aula.crt
    sudo MEM=3072 VARS_SEGUR=vars-aula.fd exemples/client/prova-client.sh http-segur <pont>
    ```

## Ho hem provat trencant-ho

| Prova, amb Secure Boot activat | Resultat |
| --- | --- |
| UKI signada, equip amb la nostra clau | ✔ Arrenca |
| La mateixa, equip amb les claus de fàbrica | ✘ La UEFI la rebutja |
| **Un byte canviat**, equip amb la nostra clau | ✘ La UEFI la rebutja |

I la línia d'ordres va dins de la signatura: ningú no hi pot afegir `init=/bin/sh`.

## El que costa

- **RAM:** la UEFI baixa el fitxer sencer abans de comprovar-lo. L'hem fet anar amb 3 GB.
- **Cada canvi és un fitxer nou.** Cal refer-la i signar-la. És el preu, i també és la gràcia.
- **La clau.** Qui la tingui pot signar el que vulgui per a tota l'aula. Fora de `boot01` si pots, amb còpia en un sobre ([Còpies segures, L5](https://diegogonzalez48.github.io/Copies-Segures/l05-claus/)) i **mai en un repositori**.
- **Tornar enrere:** una UKI antiga, amb fallades conegudes, **segueix ben signada**. Si això et preocupa, canvia la clau i retira la vella dels equips.

## Si el sistema no hi cap

La signatura pot cobrir només una **empremta** de la imatge, i la imatge viatjar a part:

- **dm-verity:** l'empremta arrel va a la línia d'ordres, dins de la UKI. El nucli comprova cada bloc quan el llegeix.
- **systemd:** les versions actuals saben baixar i comprovar la imatge soles amb `rd.systemd.pull=`, i fins i tot deduir l'adreça de la UKI que ha arrencat (des de la versió 258). És cap on va el futur.

No ho hem provat; és una bona ampliació per a 0379.

## Autoavaluació

??? question "1. Per què amb la UKI ja no cal HTTPS per tenir una imatge bona?"
    Perquè la signatura va **dins del fitxer**: tant és per on hagi arribat. HTTPS encara evita que et donin una versió antiga i que algú vegi què baixes.
??? question "2. Qui signa l'`initrd` d'una UKI?"
    Tu, juntament amb tota la resta. Aquesta és la diferència.
??? question "3. Trenta equips amb BIOS. Què en treus, d'aquesta lliçó?"
    Res directament: sense UEFI no hi ha ni Secure Boot ni UKI. Amb BIOS, l'única defensa és la xarxa ([L12](l12-defensa.md)).
