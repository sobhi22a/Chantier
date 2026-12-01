# ADR 0015 : types de local tenus en base

- Date : 26/11/2026
- Statut : proposé

## Contexte
Le type de local d'une zone était une énumération figée. L'entreprise doit pouvoir ajouter, renommer, désactiver et
supprimer des types sans nouvelle version des applications.

## Décision
- Table `RoomTypes` (`Code`, `NameFr`, `NameAr`, `IsSystem`, `IsActive`), amorcée avec les dix types d'origine.
- Les zones gardent un **code** dans `Zones.RoomType` : les codes d'origine sont inchangés, aucune donnée n'est migrée.
- Le code d'un type ajouté reprend son premier nom français et ne change plus ; renommer ne touche pas aux zones.
- Contrat : `roomType` devient une chaîne (50 caractères au plus) ; liste et gestion sous `/api/v1/room-types`.
- Le serveur refuse un type inconnu. Un type désactivé n'est plus accepté, sauf s'il est déjà celui de la zone ou s'il
  s'agit d'un type d'origine (le mobile les propose toujours : une saisie hors ligne n'est pas perdue).
- Un type d'origine ne se supprime pas ; un type ajouté se supprime s'il n'est sur aucune zone. « Autre » ne se
  désactive pas (il porte le libellé libre).
- Droits `RoomTypes.View` (tous les rôles), `Create`, `Update`, `Delete` (Admin, Conducteur de travaux).

## Conséquences
- Mobile non modifié : un type ajouté y est affiché par son code (le premier nom français), sans traduction arabe ni
  renommage, et n'est pas proposé à la saisie ; les types d'origine renommés ou désactivés y restent inchangés.
- À faire côté mobile : synchroniser la liste des types, puis régénérer le client depuis OpenAPI.
