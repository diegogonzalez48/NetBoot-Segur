# B · Resolució de problemes

Primer, **a quin pas s'ha quedat**. Després, la taula.

```text
Té adreça? ─no─► DHCP, cable, VLAN, STP
   │sí
Ha baixat el primer fitxer? ─no─► TFTP, tallafocs, nom del fitxer
   │sí
Ha arribat el menú? ─no─► etiqueta d'iPXE, HTTP
   │sí
Ha engegat el nucli? ─no─► Secure Boot, nom de l'initrd
   │sí
Ha trobat l'arrel? ─no─► xarxa a l'initrd, controladors, RAM
```

| Símptoma | Causa probable | Arranjament |
| --- | --- | --- |
| `PXE-E16: No valid offer received` | Cap DHCP respon amb dades d'arrencada | `journalctl -u dnsmasq`; per IPv6 és normal |
| `PXE-E32: TFTP open timeout` | Tallafocs o servidor equivocat | Ports 69 i alts; `next-server` |
| `NBP is too big to fit in free base memory` | Fitxer de l'arquitectura equivocada | Opció 93 |
| `Fetching Netboot Image ipxe.efi … Not Found` ✱ | El shim busca a la carpeta equivocada | `dhcp-no-override` ([L1](../l01-dhcp-tftp.md)) |
| Baixa `undionly.kpxe` sense parar ✱ | Falta l'etiqueta d'iPXE | [L4](../l04-ipxe.md) |
| `Nothing to boot` amb ProxyDHCP ✱ | iPXE antic i falta l'adreça del servidor | [L2](../l02-conviure.md) |
| HTTP Boot espera i no diu res | No tornes `HTTPClient` a l'opció 60 | [L5](../l05-http.md) |
| HTTPS Boot: `Could not retrieve NBP file size` ✱ | La UEFI no té la CA, o el certificat és RSA de 2048 | CA importada i claus de 3072 bits ([L5](../l05-http.md)) |
| `Verification failed: Security Policy Violation` i **continua** ✱ | Normal: iPXE no coneix el nucli, el shim sí | Res |
| El mateix missatge i **s'atura** | Falta l'ordre `shim`, o és el d'una altra distribució | [L6](../l06-secure-boot.md) |
| Un equip nou no accepta cap shim | Només té certificats del 2023 | Mira les signatures amb `sbverify --list` |
| `Could not open SAN device: Input/output error` ✱ | LUN 0, contrasenya o nom equivocats | LUN 1 amb `tgt` ([L8](../l08-remot.md)) |
| `Failed to write /etc/machine-id: Remote I/O error` ✱ | Overlay sobre una arrel NFSv4 | Imatge comprimida per NFS |
| El nucli mata `curl`, o l'`initrd` avisa i s'atura ✱ | Poca RAM | Treu `rd.live.ram=1`; més memòria ([L7](../l07-ram.md)) |
| `failed to download live image` | El client no arriba al web, o falta el controlador de la targeta | Imatge amb `linux-image-generic` |
| Va en virtual i en l'ordinador de veritat no | Falten controladors o microprogramari de la targeta | `NUCLI=linux-image-generic` i, si cal, el paquet `linux-firmware` |
| Falla un de cada pocs intents | **Dos DHCP** | `sudo nmap --script broadcast-dhcp-discover` |

✱ Ens ha passat fent aquest curs, i l'arranjament està comprovat.

## Tres maneres de mirar

```bash
sudo tcpdump -ni enp0s8 'port 67 or 68 or 69 or 4011' -w conversa.pcap    # i obre-ho amb Wireshark
sudo tail -f /var/log/nginx/netboot.log                                    # fins a quin fitxer ha arribat
```

I `rd.shell rd.debug` a la línia d'ordres: l'`initrd` obre una consola on ha fallat. Hi ha `ip addr`, `curl` i el registre sencer.
