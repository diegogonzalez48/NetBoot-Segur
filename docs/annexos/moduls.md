# C · Ús als mòduls

Material de suport compartit: no és cap mòdul i no canvia cap programació. Les hores són una proposta.

| Mòdul | Activitat | Què en pot fer servir | Hores |
| --- | --- | --- | --- |
| **0375** Serveis de xarxa | **A2** DHCP i arrencada per xarxa (setm. 15–18) | L0, L1, L2 (Kea i relay) i lab 1. És l'encaix principal | 4–6 |
| **0371** Fonaments de maquinari (1r) | A5 Imatges i desplegament amb FOG (setm. 16–21) | L0 i L10: què hi ha a sota de FOG | 1–2 |
| **0369** Implantació de SO (1r) | A1 i A8 Instal·lació i desplegament | L10: fitxers de respostes | 2 |
| **0370** Xarxes | A4 *Relay* de DHCP · A5 VLAN | L2 | 1 |
| **0374** Administració de SO | A1 Arrencada, IPMI i Proxmox (setm. 1–3) | L6, L7 i la BMC de la L11 | 2–3 |
| **C037** Seguretat | A1 PKI · A4 Commutador i *DHCP snooping* (setm. 13–17) | L5 (HTTPS), L9 i L12 | 3–4 |
| **C038** Hacking ètic | A4 Xarxa (setm. 13–17) | Lab 2, amb compromís ètic i a la VLAN aïllada | 2 |
| **0379** Projecte | A7 Execució al laboratori | Lab 4 sencer com a proposta de projecte | 6 o més |

## Compte amb la xarxa del laboratori

- La xarxa 10.20.0.0/24 és la mateixa de `fog01` (0371). FOG i `boot01` **no poden fer de DHCP alhora**.
- C037 A4 i C038 A4 coincideixen en el calendari: el lab 2 encaixa en el model porpra (C038 ataca, C037 hi posa *DHCP snooping* i ho tornen a provar).

## Altres guies del centre

- [Còpies segures](https://diegogonzalez48.github.io/Copies-Segures/): on guardar la clau de signar.
- [Ansible segur](https://diegogonzalez48.github.io/Ansible-Segur/): configurar els equips després d'arrencar.
- [Vagrant segur](https://diegogonzalez48.github.io/Vagrant-Segur/) i [Incus segur](https://diegogonzalez48.github.io/Incus-Segur/): quan no cal arrencar cap ordinador de veritat.
