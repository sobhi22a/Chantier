# ADR 0027 : Pointage hors ligne du chef de chantier

**Date :** 2026-12-14 · **Statut :** Appliquée, à valider · **Complète :** ADR 0009, ADR 0011 · **Dans la lignée de :** ADR 0026 (données sur le téléphone)

## Contexte
Le chef de chantier signale sur place qui n'est pas arrivé, souvent sans réseau. Le pointage mensuel existait sur le web et l'API, pas sur le téléphone.

## Décision
- **Synchronisé** (entité `attendance`, avec `Attendance.Update` seulement) : personne, date, signalement (absent, demi-journée, retard), motif, auteur. Les noms viennent de `sitePerson` (désormais aussi envoyé avec `Attendance.Update`) et de `member`. **Jamais** de salaire, tarif, téléphone ni paie (règle de l'ADR 0026).
- **Périmètre** : personnes des chantiers de l'utilisateur ; **mois en cours et précédent**. Les lignes plus anciennes sont effacées du téléphone.
- **Écriture** : une opération `update` par saisie, avec la valeur vue au moment du choix (`base`). Aucune ligne = présent. Rejouable sans doublon (`clientId`, journal de synchronisation).
- **Conflit** : deux saisies différentes pour la même personne et le même jour : **la première arrivée est gardée** (ADR 0011), l'autre apparaît « à vérifier ». Toucher un choix sur l'écran vaut nouvelle décision.
- **Affectation** : un nouvel affecté (utilisateur ou ouvrier) reçoit les saisies anciennes (« toucher »).

## Conséquences
- Le motif, texte libre, est lisible sur un téléphone non chiffré : ne pas y saisir de donnée médicale détaillée.
- Schéma mobile 7 : au premier lancement après mise à jour, les données sont relues une fois du serveur ; les saisies en attente sont gardées.
- Un retrait d'affectation ne retire pas tout de suite les saisies déjà reçues : elles ne sont plus affichées (liste des personnes du chantier) et sont purgées à la déconnexion ou après la fenêtre.
