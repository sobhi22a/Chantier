# ADR 0021 : raccourcis du flux des demandes

- Date : 28/11/2026
- Statut : accepté
- Complète : ADR 0018 (bon de commande), ADR 0019 (demande à plusieurs lignes)

## Contexte
Dernier lot du plan `flux-demandes-simplifie.md` : retirer des étapes et de la ressaisie sans créer de statut ni
assouplir les droits.

## Décision
- **Validation d'office** : une demande créée par quelqu'un qui a `Requests.Approve` passe directement à `Validated`
  (web, mobile et synchronisation). L'historique garde « créée » puis « validée », au même nom.
- **Réception toujours manuelle** (révision du 30/11/2026, demande de l'utilisateur ; remplace la « réception
  d'office » du 28/11/2026) : une livraison ne fait jamais passer la demande à `Received`. Complète, elle la laisse
  `Delivered` (« à réceptionner ») ; après la saisie (web et mobile, « Tout livré » compris), qui a `Requests.Receive`
  se voit demander « Réceptionner maintenant ? », avec « Réceptionner » ou « Plus tard ».
- **Bon de commande en entier** : `GET …/purchase-orders/{id}` (qui voit les demandes) ; téléphone du fournisseur et
  prix selon `SupplierPhone.View` et `Prices.View`, total calculé par le serveur, lignes sans prix comptées à part.
  Sert à l'impression et à « Tout livré ».
- **« Tout livré »** : pas de nouvel endpoint. Le client crée une livraison par ligne restante (mêmes règles, un
  `clientId` par livraison) ; hors ligne, ce sont des opérations ordinaires de la file.
- **Répartition par fournisseur habituel** : web seul, un appel `POST …/purchase-orders` par chantier et fournisseur.
- **Modèles de demande** (`RequestTemplate`) : globaux, un nom unique et 1 à 30 lignes (produit ou nom libre, quantité,
  unité), validées comme des lignes de demande. Ni chantier, ni zone, ni date, ni prix. Pas de modification : supprimer
  et enregistrer de nouveau. Droits `RequestTemplates.Create/Delete` (Admin, ConducteurTravaux, ChefChantier).

## Conséquences
- Tant que la demande n'est pas réceptionnée, ses livraisons se corrigent et s'annulent : une faute de frappe se
  rattrape avant la réception.
- Le conducteur ne peut plus ajuster la quantité de ses propres demandes à la validation : il les modifie avant
  l'envoi, ou les annule.
- « Tout livré » n'est pas tout ou rien : chaque livraison est un fait de chantier enregistré séparément.
- Un modèle peut contenir un produit désactivé ensuite : la ligne est signalée et à remplacer à la saisie.
- Variantes écartées : modèles par chantier ; modèles synchronisés sur le mobile (le mobile duplique une demande).
