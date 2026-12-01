# ADR 0020 : sous-statuts libres et libellés des statuts

- Date : 28/11/2026
- Statut : accepté
- Complète : ADR 0011 (synchronisation), ADR 0019 (demande à plusieurs lignes)

## Contexte
L'utilisateur veut « gérer les statuts » (créer, modifier, supprimer). Les 8 statuts d'une demande pilotent les
transitions, les droits, le calcul des livraisons et la synchronisation : les rendre libres imposerait de réécrire ces
règles et le mobile.

## Décision
- Les **8 statuts système restent fixes**. L'administrateur peut seulement changer leur libellé (FR, AR) et leur
  couleur (`RequestStatusSetting` ; champs vides = valeur d'origine). Pas d'ordre modifiable : il suit le flux.
- **Sous-statut** (`RequestSubStatus`) : libre, global, rattaché à un statut système, avec nom FR obligatoire, nom AR,
  couleur d'une palette fixe, ordre et actif/inactif. Nom unique par statut système. Supprimable s'il n'est sur aucune
  demande, sinon désactivable (422 `SOUS_STATUT_UTILISE`).
- Posé **à la main** sur une ligne (`POST …/requests/{id}/sub-status`), seulement si son statut système est celui de la
  ligne (`SOUS_STATUT_INCOMPATIBLE`) et s'il est actif (`SOUS_STATUT_INACTIF`). **Effacé dès que le statut change**.
  Tracé dans l'historique (`SubStatusChanged`). **Aucun effet sur les règles.**
- Droits : `RequestStatuses.Create/Update/Delete` (Admin) ; `Requests.SetSubStatus` (Admin, ConducteurTravaux, Achats,
  ChefChantier).
- Synchronisation : le sous-statut est **recopié dans la ligne** (`subStatus` : nom, couleur) ; le modifier fait avancer
  la version des lignes qui le portent. Les libellés système changés voyagent avec `GET /settings/materials`.

## Conséquences
- Le mobile affiche sous-statut et libellés ; il ne les pose pas (web seulement).
- Un statut système renommé ne change ni les codes de l'API ni les règles : la documentation et le support doivent
  citer le code (`Ordered`) en cas de doute.
- Pas de filtre ni de compteur par sous-statut.
- Variante écartée : statuts entièrement libres.
