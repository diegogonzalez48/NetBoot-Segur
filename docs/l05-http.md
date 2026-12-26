# L5 · HTTP Boot

!!! abstract "En 1 minut"
    La UEFI sap baixar un `.efi` **directament per HTTP**: ni TFTP, ni PXE, ni carregador entremig. Si a més és **HTTPS**, l'equip comprova que el servidor és qui diu ser. És el camí recomanat per a equips nous.

## Què canvia

| | PXE clàssica | HTTP Boot |
| --- | --- | --- |
| Primer fitxer | TFTP, UDP, blocs d'un en un | HTTP, TCP |
| Mida raonable | Menys d'1 MB | **Centenars de MB**: a la [L9](l09-uki.md) baixem un sistema sencer |
| Travessa encaminadors i tallafocs | Amb dificultat | Com qualsevol web |
| Autentica el servidor | Mai | Amb HTTPS, sí |
| BIOS | Sí | No |

El client es presenta diferent: opció 60 `HTTPClient` i opció 93 amb un **16**. El servidor ha de fer dues coses:

```ini
dhcp-boot=tag:uefihttp,tag:!ipxe,http://10.20.0.20/uefi/ipxe-shim.efi    # una adreça sencera, no un nom
dhcp-option-force=tag:uefihttp,tag:!ipxe,60,HTTPClient                   # i tornar-li el seu «HTTPClient»
```

!!! warning "La resposta que es llença en silenci"
    Sense l'opció 60 de tornada, la UEFI considera que la resposta no va per a ella i continua esperant. No hi ha cap missatge d'error. És la primera cosa a mirar quan «l'HTTP Boot no fa res».

Així es veu quan va bé (sortida real):

```text
>>Start HTTP Boot over IPv4....
  Station IP address is 10.20.0.135
  URI: http://10.20.0.20/uefi/ipxe-shim.efi
  File Size: 1038920 Bytes
```

## Sense tocar el DHCP

Moltes UEFI deixen **escriure l'adreça a mà** al menú (*Boot → HTTP Boot Configuration*, *UEFI HTTP Boot URI*, segons el fabricant). El DHCP només dona adreça. Va molt bé per a un equip solt o per a un servidor que gestiones per la BMC.

## HTTPS

Amb HTTP, un veí de xarxa pot respondre en lloc teu. Amb HTTPS, l'equip ha de tenir a dins **el certificat de la teva CA**:

1. Una CA pròpia i un certificat per a `boot01` amb el nom **i l'adreça IP** al `subjectAltName`. Amb claus **RSA de 3072 bits o més**.
2. Importar la CA a la UEFI: *Secure Boot / TLS Auth Configuration → Server CA Configuration → Enroll Cert*. **A cada equip.**
3. Canviar `http://` per `https://` al DHCP.

Ho vam provar amb la mateixa màquina i el mateix servidor:

| La UEFI té la nostra CA? | Resultat |
| --- | --- |
| No | No arrenca: rebutja el servidor |
| Sí | Baixa i executa el carregador |

!!! warning "RSA de 2048 ja no serveix a tot arreu"
    Amb la UEFI virtual d'Ubuntu 24.04, un certificat RSA de 2048 bits funcionava. Amb la d'Ubuntu 26.04 (OVMF 2025.11), **el mateix certificat** es rebutja, i el missatge no diu per què:

    ```text
    Error: Could not retrieve NBP file size from HTTP server.
    Error: Unexpected network error.
    ```

    Només canviant la clau de la CA i la del servidor a 3072 bits, arrenca amb totes dues.

    | Clau de la CA i del servidor | UEFI d'Ubuntu 24.04 | UEFI d'Ubuntu 26.04 |
    | --- | --- | --- |
    | RSA 2048 | ✔ | ✘ |
    | **RSA 3072** | ✔ | ✔ |
    | Corba el·líptica P-256 (la que fa `step-ca` a C037) | ✘ | ✔ |

    Per a un ordinador de veritat, prova-ho: depèn de l'any del microprogramari. RSA 3072 és la tria més segura.

!!! note "Fins on arriba"
    HTTPS protegeix **la baixada que fa la UEFI**. Si després iPXE demana el menú i el nucli per `http://`, aquella part torna a anar sense protecció. O tot per HTTPS, o tot en un sol fitxer signat.

??? info "HTTPS amb iPXE"
    iPXE també entén `https://`, però confia en les CA que porta **compilades**, i per a les altres consulta un servei propi per internet. Per fer servir una CA pròpia cal compilar-lo amb `TRUST=ca.crt`, i això el deixa sense la signatura oficial. En una xarxa aïllada amb Secure Boot, la sortida neta
    és la [L9](l09-uki.md).

## Autoavaluació

??? question "1. L'equip té «PXE» activat i «HTTP Boot» no. Rebrà l'adreça `http://…`?"
    No: enviarà l'arquitectura 7, no la 16, i el servidor li donarà el fitxer per TFTP.
??? question "2. Per què el certificat necessita l'adreça IP a dins?"
    Perquè l'adreça que donem és `https://10.20.0.20/…`. La UEFI compara el que hi ha a la URL amb el certificat, com un navegador.
??? question "3. HTTPS garanteix que la imatge és bona?"
    No. Garanteix **d'on ve**. Si han entrat al servidor, et servirà la imatge dolenta amb un certificat perfecte.
