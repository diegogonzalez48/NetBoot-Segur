# Lab 2 · L'intrús

!!! abstract "Objectiu"
    Comprovar amb les teves mans **què protegeix Secure Boot i què no**. Manipules la teva pròpia imatge, l'arrenques, i després tanques el forat amb una UKI. Temps: 90 minuts.

!!! danger "Regles"
    Només sobre **el teu** `boot01` i a la xarxa aïllada, amb el compromís ètic signat. La manipulació és un avís de text inofensiu. El guió només s'executa si existeix `/etc/netboot/laboratori`: no el creïs mai en un servidor de veritat.

## 1. Baixa't el que és «privat»

Des d'un client qualsevol, sense cap contrasenya:

```bash
curl -O http://10.20.0.20/ubuntu/arrel.squashfs
unsquashfs -l arrel.squashfs | grep -E 'authorized_keys|shadow|ssh_host'
```

**Pregunta:** què has pogut llegir? Hi ha res que no hi hauria de ser?

## 2. Canvia l'initrd

```bash
sudo mkdir -p /etc/netboot && sudo touch /etc/netboot/laboratori
sudo exemples/lab2-atac/manipula.sh
```

```bash title="exemples/lab2-atac/manipula.sh"
--8<-- "exemples/lab2-atac/manipula.sh"
```

Fixa't que **no ha calgut cap clau ni refer res**: només enganxar un arxiu al darrere d'un altre.

## 3. Arrenca'l amb Secure Boot activat

Client UEFI, amb Secure Boot i les claus de fàbrica. Apunta-ho abans de mirar: **arrencarà?**

??? success "El que vam obtenir"
    ```text
    [    0.000000] secureboot: Secure boot enabled
    == MANIPULAT: aquest sistema no es el que vas preparar
    == ON-SOC FET
    ```
    Secure Boot activat, cap error, i el canvi s'ha executat com a `root` abans que el sistema.

Desfés-ho: `sudo mv /srv/netboot/www/ubuntu/initrd.bo /srv/netboot/www/ubuntu/initrd.img`.

**Pregunta:** `sha256sum -c SHA256SUMS` ho hauria detectat. Per què no és una defensa? On és el fitxer `SHA256SUMS`?

## 4. Tanca el forat

Segueix la [L9](../l09-uki.md): crea la clau, fes la UKI, importa el certificat a un client de 3 GB i arrenca'l per HTTP Boot. Després:

```bash
cd /srv/netboot/www && sudo cp aula.efi aula.bona
printf X | sudo dd of=aula.efi bs=1 seek=200000000 conv=notrunc      # un sol byte
```

| Prova | Què esperes? | Què ha passat? |
| --- | --- | --- |
| UKI bona, client amb la teva clau | | |
| UKI bona, client **sense** la teva clau | | |
| UKI amb un byte canviat, client amb la teva clau | | |

## 5. Qui guanya ara?

Ets l'atacant i la UKI és a tot arreu. Et queden aquests camins. Per a cadascun, digues **si funciona i quin control de la [L12](../l12-defensa.md) l'atura**:

1. Entrar a `boot01` i trobar-hi `/root/claus-sb/aula.key`.
2. Servir una UKI de fa sis mesos, amb una fallada coneguda, ben signada.
3. Entrar a la UEFI d'un equip sense contrasenya.
4. Apagar `boot01`.

??? success "Solució"
    1. **Funciona, i és el pitjor**: signes el que vols. Per això la clau no ha de ser aquí.
    2. **Funciona**: la signatura no diu si és vella. Cal canviar la clau i retirar l'antiga, i HTTPS dificulta servir-la.
    3. **Funciona** en aquell equip: hi afegeixes la teva clau o treus Secure Boot. L'atura la contrasenya de la UEFI.
    4. Ningú no arrenca de nou. Els que ja estan a la RAM continuen. És un problema de **disponibilitat**, i la signatura no hi fa res.

## Entrega

Les dues taules, les respostes i un paràgraf per a una direcció que diu: «Ja tenim Secure Boot, oi que estem protegits?».
