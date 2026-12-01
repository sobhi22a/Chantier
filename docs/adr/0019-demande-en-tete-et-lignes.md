# ADR 0019 : demande = un en-tête et des lignes

- Date : 27/11/2026
- Statut : accepté
- Complète : ADR 0011 (synchronisation), ADR 0018 (bon de commande)

## Contexte
Une demande = un seul produit : cinq produits donnaient cinq numéros `DEM`. L'utilisateur veut « une demande avec un
en-tête et une liste ». Le statut, la commande, les livraisons et la synchronisation reposent sur `MaterialRequest`.

## Décision
- **Ne rien casser** : `MaterialRequest` devient la **ligne** ; on ajoute l'entité d'en-tête `RequestGroup`
  (chantier, numéro `DEM-nnn`, `clientId`, remarque générale, auteur, date).
- La ligne garde statut, zone, date de besoin, urgence et remarque. Les valeurs communes se saisissent une fois à
  l'écran et sont recopiées sur les lignes : l'en-tête ne les stocke pas (pas de double vérité).
- **Numéro de ligne affiché** : la ligne 1 porte le numéro de la demande (`DEM-014`), les suivantes ajoutent leur rang
  (`DEM-014/02`, `DEM-014/03`). Chaque ligne reste désignée sans ambiguïté sur les livraisons, les bons et le mobile, et
  l'index unique `(SiteId, Number)` existant ne change pas : la migration ne supprime rien.
- Le numéro `DEM` est consommé par l'en-tête, dans la transaction de création (aucun trou).
- 30 lignes au plus par demande.
- `POST /sites/{siteId}/request-groups` : toutes les lignes ou aucune, idempotent par `clientId`.
  `POST …/requests` reste : elle crée une demande d'une ligne.
- **Hors ligne** : l'opération `request/create` accepte `groupClientId` et `groupNote`. La première ligne reçue crée
  l'en-tête, les suivantes s'y ajoutent (verrou applicatif par `groupClientId`). Sans `groupClientId` (ancien
  téléphone), la ligne a son propre en-tête. Seul l'auteur d'un en-tête peut y ajouter une ligne.
- Valider, refuser, commander et livrer restent **par ligne** ; « Valider la demande » enchaîne ses lignes par le
  traitement par lot existant.
- Migration : chaque demande existante reçoit un en-tête d'une ligne (même identifiant, même numéro).

## Conséquences
- La migration réécrit les demandes : chaque téléphone les recharge une fois.
- `lineCount` n'est pas synchronisé (il serait périmé) : le mobile compte les lignes qu'il possède.
- Les compteurs des onglets comptent toujours des **lignes**.
- Une page de liste peut couper une demande en deux : le web indique « 2 lignes sur 3 ».
- Une ligne ne s'ajoute pas, sur le web, à une demande déjà créée.
