# ADR 0018 : bon de commande numéroté

- Date : 27/11/2026
- Statut : accepté
- Complète : ADR 0012 ; remplace H-MAT-20

## Contexte
La commande n'avait pas de numéro : le seul « n° de bon de commande » était saisi à la main, facultatif, non unique et
introuvable par la recherche. Une commande groupée envoyait N commandes séparées, avec des réussites partielles.
La société veut suivre ses commandes par numéro. Choix de l'utilisateur : numéro créé **au clic « Commander »**,
unique **par chantier**.

## Décision
- Entité `PurchaseOrder` : numéro `BC-nnn`, chantier, fournisseur, date, auteur. La commande existante
  (`MaterialOrder`) en devient la **ligne** ; sa règle « une commande active par demande » ne change pas.
- Numéro attribué par `ISiteNumbering` **dans la transaction** qui écrit le bon : pas de doublon en parallèle, pas de
  trou après un refus. La base refuse un doublon : index unique `(SiteId, Number)`, sans filtre.
- Toute nouvelle commande a un bon, y compris la commande d'une seule demande (`POST …/requests/{id}/order`).
- `POST /sites/{siteId}/purchase-orders` : 1 à 50 demandes, **tout ou rien**, idempotent par `clientId`. Les demandes
  refusées sont listées dans `errors` (identifiant puis code).
- Le numéro `BC` **n'est pas une donnée commerciale** : renvoyé dans `order.number` à qui voit la demande.
- L'ancien `purchaseOrderNumber` reste, sous le nom d'écran « Référence externe », toujours réservé à `Prices.View`.
- Un bon n'a qu'un fournisseur : le changer sur une demande d'un bon partagé est refusé (`BON_DE_COMMANDE_PARTAGE`).
- Une commande annulée garde son numéro dans l'historique ; commander à nouveau prend le numéro suivant.
- `GET /order-suggestions/suppliers` : dernier fournisseur actif par produit, sur les chantiers visibles.
- Les commandes antérieures **ne reçoivent pas** de numéro (aucun numéro inventé après coup).

## Conséquences
- Deux chantiers ont chacun un `BC-001` : citer le chantier avec le numéro.
- Non fait : bon imprimable, liste dédiée des bons, affichage du numéro sur le mobile (le garde-fou local écarte la
  clé), partage de la quantité d'une demande entre deux fournisseurs.
- Le client mobile généré était déjà en retard sur le contrat avant cette décision : à régénérer à part.
