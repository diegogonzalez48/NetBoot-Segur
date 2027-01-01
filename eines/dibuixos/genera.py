"""Genera els dibuixos del web.

    python3 eines/dibuixos/genera.py    ->  docs/assets/images/*.svg

Els SVG es desen al repositori: el web no carrega cap script ni cap CDN.
Per canviar un dibuix, edita aquest fitxer i torna'l a executar; no retoquis
els SVG a mà. L'estil (estil.py) és el mateix a tots els mòduls.
"""
from estil import *


def mapa():
    d = Dibuix("mapa-quatre-passos", 420, "Quatre preguntes, i a cada una es pot triar",
        "Qui em guia: DHCP, ProxyDHCP o HTTP Boot. Quin carregador: PXELINUX, GRUB, iPXE o cap si hi ha una UKI. D'on surt el nucli: TFTP o HTTP. On viu el sistema: RAM, NFS, iSCSI o el disc local.")
    for i, (q, s, ops, c) in enumerate((("Qui em guia?", "el microprogramari", ("DHCP complet", "ProxyDHCP", "HTTP Boot"), "b"), ("Quin carregador?", "el primer fitxer (NBP)", ("PXELINUX", "GRUB signat", "iPXE", "cap: UKI"), "l"), ("D'on surt el nucli?", "nucli i initrd", ("TFTP", "HTTP o HTTPS"), "o"), ("On viu el sistema?", "l'arrel ( / )", ("tot a la RAM", "NFS", "iSCSI o NBD", "disc local"), "t"))):
        x = 28 + i * 190; col = C[c][0]; d.caixa(x, 62, 174, 262, C[c][1], col, 10, 1.8); d.numero(x + 87, 84, i + 1, col); d.text(x + 87, 120, q, 15, col, pes=700); d.text(x + 87, 139, s, 13, SUAU)
        for j, o in enumerate(ops): tria = o in ("DHCP complet", "iPXE", "HTTP o HTTPS", "tot a la RAM"); d.caixa(x + 12, 154 + j * 40, 150, 32, col if tria else FONS, col, 6, 1.5); d.text(x + 87, 175 + j * 40, o, 14, "#ffffff" if tria else TINTA, pes=700 if tria else 400)
        if i < 3: d.linia([(x + 175, 92), (x + 189, 92)], TINTA, 3, fletxa=True)
    d.nota(340, "En fosc, una combinació que funciona amb equips nous. Les altres també valen: depèn de la teva xarxa.", "Els passos 1 i 2 depenen de BIOS o UEFI. Els 3 i 4, gairebé gens.")
    return d


def bucle():
    d = Dibuix("bucle-ipxe", 400, "Per què iPXE es baixa a si mateix sense parar",
        "La PXE de l'equip demana DHCP i rep iPXE. iPXE torna a demanar DHCP. Si el servidor respon el mateix, torna a baixar iPXE i es repeteix. Si el servidor reconeix iPXE, li dona un guió.")
    for y, t, c in ((62, "Sense condició", "v"), (190, "Si el client ja és iPXE, una altra resposta", "t")):
        col = C[c][0]; d.zona(28, y, 744, 116, t, c); d.bloc(130, y + 70, 150, 54, "PXE de l'equip", c="g"); d.linia([(207, y + 70), (284, y + 70)], col, 2.8, fletxa=True); d.text(246, y + 60, "TFTP", 13, col, pes=700); d.bloc(350, y + 70, 124, 54, "iPXE", c=c, ple=True, mida=17)
        d.linia([(414, y + 70), (500, y + 70)], col, 2.8, fletxa=True); d.text(457, y + 60, "DHCP", 13, col, pes=700)
        if c == "v": d.bloc(590, y + 70, 174, 54, "«baixa iPXE»", "la mateixa resposta", c="v"); d.linia([(590, y + 41), (590, y + 26), (350, y + 26), (350, y + 41)], col, 2.8, fletxa=True); d.creu(720, y + 70)
        else: d.bloc(590, y + 70, 174, 54, "«executa menu.ipxe»", "per HTTP", c="t", mida=14); d.be(720, y + 70)
    d.nota(322, "iPXE diu qui és quan demana DHCP (opció 77, «iPXE»). El servidor ho ha de mirar.", "Símptoma al registre: el mateix fitxer, baixat una vegada i una altra cada pocs segons.")
    return d


def secure():
    d = Dibuix("cadena-secure-boot", 430, "Cada baula comprova la següent, fins que deixa de fer-ho",
        "UEFI confia en Microsoft i comprova el shim d'iPXE, aquest comprova iPXE i, amb el shim d'Ubuntu, es comprova el nucli signat per Canonical. L'initrd, la línia d'ordres i la imatge del sistema no els comprova ningú.")
    d.cadena(112, (("g", "UEFI", "claus de Microsoft"), ("t", "snponly-shim.efi", "signat: Microsoft"), ("t", "snponly.efi", "signat: iPXE"), ("t", "vmlinuz", "signat: Canonical")), 70, 28, 772, 34)
    d.text(686, 166, "amb el shim d'Ubuntu", 13, SUAU); d.be(686, 190); d.text(60, 190, "Comprovat fins aquí", 15, TEAL, "start", 700); d.linia([(212, 185), (664, 185)], TEAL, 2.4, "5 4")
    d.zona(28, 214, 744, 106, "No ho comprova ningú", "v")
    for x, t, s in ((154, "initrd.img", "el primer sistema"), (400, "línia d'ordres", "què s'ha de muntar"), (646, "arrel.squashfs", "tot el sistema")): d.caixa(x - 108, 246, 216, 58, FONS, VERMELL, 8, 1.7, "6 4"); d.text(x, 271, t, 15, VERMELL, pes=700, mono=True); d.text(x, 291, s, 13)
    d.nota(336, "Secure Boot actiu no vol dir «tot verificat»: qui canviï la imatge al servidor, entra a tots els equips.", "Dues sortides: una UKI signada, que ho ajunta tot en un fitxer, o comprovar la signatura abans de muntar.", "I HTTPS, perquè ningú no la canviï pel camí.")
    return d


desa(mapa, bucle, secure)
