# ADR 0022 : prix sur la fiche produit, copié et modifiable sur la commande

- Date : 29/11/2026
- Statut : proposé
- Complète : ADR 0012 (données commerciales), 0018 (bon de commande) ; plan `commande-prix-produit-total-impression.md`

## Contexte
Le prix était retapé à chaque commande et restait facultatif. L'entreprise veut un prix toujours présent sur la fiche
produit, copié dans la commande, et pouvoir l'ajuster au moment de commander.

## Décision
- **Fiche produit** : `Products.UnitPrices`, un prix par groupe d'unités convertibles, obligatoire pour l'unité par
  défaut. Saisie : `Products.Create/Update` et `Prices.View`. Jamais renvoyé sans ce droit ni synchronisé.
- **Commande** : le prix, l'unité qu'il chiffre et la masse du sac sont **figés** sur la ligne. Changer la fiche ne
  touche aucune commande ni livraison.
- **Prix propre à une commande** : à la création ou à la modification, `unitPrice` remplace le prix pour cette commande
  seulement, dans la même unité (`Prices.View`). La fiche ne change pas. Un écart est tracé (`OrderCommercialEdited`).
- Le prix de la fiche reste obligatoire pour commander : un produit sans prix ou hors catalogue se complète d'abord.
- **Montants** : calculés par le serveur ; l'aperçu (`POST /order-suggestions/prices`) n'écrit rien et sert aussi à
  détecter un changement de prix (`expectedAmount`, `PRIX_MODIFIE`).
- Produits et commandes antérieurs : aucun prix inventé ; une commande sans `PriceUnit` garde son prix par unité de la
  demande.

## Conséquences
- Après la migration, les produits existants n'ont pas de prix : leurs commandes attendent la saisie.
- Le prix se corrige sur la commande tant qu'elle n'est pas entièrement livrée.
- Mobile non modifié.
