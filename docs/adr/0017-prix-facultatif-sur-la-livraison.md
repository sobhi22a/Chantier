# ADR 0017 : prix unitaire facultatif sur la livraison

- Date : 27/11/2026
- Statut : proposé

## Contexte
Une livraison n'avait pas de prix propre : sa valeur venait du prix de la commande (H-ARCH-07). L'entreprise veut saisir
le prix quand il figure sur le bon, y compris pour une livraison sans commande, et saisir plusieurs livraisons d'un coup.

## Décision
- `Deliveries.UnitPrice` (DZD, facultatif) : prix d'une unité **de la livraison**, mêmes bornes qu'un prix de commande.
- Montant : quantité livrée × prix propre ; sinon quantité convertie × prix de la commande ; sinon aucun. La valeur
  reçue d'une demande reste la somme des montants arrondis de ses livraisons.
- Saisir ou changer ce prix demande `Prices.View` (403 sinon) ; il n'est ni renvoyé sans ce droit, ni synchronisé.
- Un prix se remplace, il ne s'efface pas ; son changement a son propre événement `DeliveryPriceEdited`, sensible.
- **Plusieurs livraisons** : écran web seulement ; chaque ligne crée une livraison avec son `clientId`, sur l'API
  existante. Pas d'entité « bon de livraison » groupée.

## Conséquences
- Remplace H-ARCH-07 pour les livraisons qui portent un prix. La commande n'est pas modifiée par ce prix.
- Mobile non modifié : il ne saisit pas de prix.
