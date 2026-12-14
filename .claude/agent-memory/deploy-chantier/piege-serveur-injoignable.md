---
name: piege-serveur-injoignable
description: « ssh port 22 Connection timed out » au déploiement quand le poste n'est pas sur le réseau local du serveur
metadata:
  type: project
---

`etat` échoue avec « connect to host 192.168.1.6 port 22: Connection timed out » quand le Wi-Fi du poste est sur un autre réseau (constaté le 2026-12-14 : adresse 172.20.10.x, type partage de connexion).

**Why:** le serveur n'a qu'une adresse de réseau local ; ce n'est ni la clé SSH ni le script.

**How to apply:** vérifier l'adresse du poste (`ipconfig`, lecture seule, attendu 192.168.1.x), demander à l'utilisateur de rejoindre le réseau du serveur, puis relancer. Ne pas toucher au réseau, VPN, WARP ni pare-feu.

Confirmé le 2026-12-14 : de nouveau joignable sans aucune intervention côté serveur, déploiement normal ensuite.
