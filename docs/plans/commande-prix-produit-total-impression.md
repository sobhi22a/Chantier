# Plan : fenêtre de commande, prix porté par le produit, total et impression

- Date : 28/11/2026
- Statut : proposé (aucun code modifié)
- S'appuie sur : ADR 0012 (données commerciales), 0017 (prix de livraison), 0018 (bon de commande), 0021 (raccourcis)

## 1. Existant
- Deux fenêtres : `OrderFormModal` (une demande, formulaire) et `GroupOrderModal` (plusieurs demandes, tableau).
- Le produit n'a **aucun prix** ; le prix est tapé à chaque commande (`MaterialOrder.UnitPrice`, facultatif).
- `ProductResponse` sert aussi à la synchronisation mobile : un prix ajouté tel quel serait envoyé à tous les rôles.
- La page d'un bon de commande a déjà le total (calculé par le serveur) et l'impression FR/AR ; on n'y arrive que par le lien `BC-nnn`.
- `Orders.Create` : Admin et Achats, qui ont aussi `Prices.View`, `Products.Create/Update` et `Requests.LinkProduct`.

## 2. Fenêtre de commande unique
- Une seule fenêtre pour 1 à 50 demandes, y compris la modification d'une commande : toujours le tableau.
- Large (environ 1100 px), plein écran sur téléphone ; en-tête en grille, tableau, remarque, total et boutons fixés en bas.
- Colonnes : Demande, Produit, Quantité, Unité, Prix unitaire HT (lecture seule), Montant HT ; Fournisseur en répartition.

```
Commander                                                              [X]
Fournisseur [ Cimenterie Sigma (fictive) v ]
Date commande [28/11/2026]   Livraison prévue [        ]   Réf. externe [      ]
+---------+--------------+----------+-------+---------------+--------------+
| Demande | Produit      | Quantité | Unité | Prix unit. HT | Montant HT   |
+---------+--------------+----------+-------+---------------+--------------+
| DEM-004 | Ciment       |        2 | T     | 900,00 / sac  |    36 000,00 |
| DEM-005 | Sable        |       10 | m3    | Prix manquant : fiche produit |
+---------+--------------+----------+-------+---------------+--------------+
Remarque [                                                              ]
                                          Total HT : 36 000,00 DZD
                                               [Annuler]  [Commander]
```
(Prix fictifs. Le bouton « Commander » reste inactif tant qu'une ligne n'a pas de prix.)

## 3. Prix porté par le produit
### Catalogue
- Prix **obligatoire** à la création et à la modification d'un produit, pour son unité par défaut.
- `sac`, `kg`, `t` : prix converti par le serveur avec la masse du sac.
- Unités sans conversion (sable et gravier : m³ et T) : un prix par unité. Table `ProductUnitPrices (ProductId, Unit, Price)`.
- Saisie : `Products.Create/Update` **et** `Prices.View`.
- Le prix n'est renvoyé qu'avec `Prices.View` ; la synchronisation utilise un type **sans prix**. Mobile inchangé.
- Produits existants : aucun prix inventé ; badge « Prix manquant » et filtre. Données de démonstration : prix fictifs.

### Commande
- Le serveur **copie** le prix à la création de la commande : prix, unité du prix et masse du sac figés sur la ligne
  (colonnes ajoutées, aucune suppression). Montant = quantité convertie dans l'unité du prix x prix, arrondi loin de zéro.
- `unitPrice` disparaît des requêtes de création et de modification d'une commande.
- Changer le prix sur la fiche produit ne touche **aucune commande existante**. Modifier une commande garde son prix.
- Commandes antérieures (sans unité de prix) : calcul actuel conservé.
- Montants des livraisons (`DeliveryService`, `RequestRecalculator`) : même unité et masse figées.
- Produit sans prix : refus `PRIX_PRODUIT_MANQUANT`, ligne par ligne.
- Prix changé entre l'ouverture et « Commander » : le client envoie le total vu, refus `PRIX_MODIFIE` s'il diffère.
- Produit hors catalogue (nom libre) : « Ajouter au catalogue » (nom, unité, prix) puis rattachement (existant).
- Prix faux sur une commande : corriger la fiche, annuler la commande, recommander (impossible après une livraison).

## 4. Total et impression
- `POST /sites/{siteId}/purchase-orders/preview` : mêmes demandes, n'écrit rien, ne prend aucun numéro ; renvoie prix,
  montants, total par bon, total général et motifs de blocage. Le client ne calcule rien.
- Après « Commander » : la fenêtre affiche les bons créés avec « Imprimer » et « Ouvrir le bon ».
- « Imprimer le bon » dans le menu d'une demande commandée.
- Impression : réutiliser `PurchaseOrderDocument` ; ajouter la colonne Unité et le libellé « Total HT ».

## 5. Lots
| Lot | Contenu | Parties |
|---|---|---|
| A | Prix produit, copie sur la commande, ADR 0022, migration additive, tests | Serveur, écran Produits |
| B | Fenêtre unique, aperçu et total | Serveur (aperçu), web |
| C | Impression depuis la fenêtre et le menu | Web |

## 6. Aides proposées (hors périmètre)
- Saisie des prix manquants en liste (une colonne modifiable sur l'écran Produits).
- Historique des prix d'un produit (ancien, nouveau, qui, quand).
- Page « Bons de commande » : liste, total, impression.

## 7. Questions ouvertes
| Question | Proposition par défaut |
|---|---|
| TVA sur le bon (taux, TTC) ? | Total HT seul |
| Prix facultatif de la livraison (ADR 0017) : le garder ? | Oui : c'est le prix écrit sur le bon de livraison |
| En-tête société sur l'impression (nom, adresse, identifiants) ? | À fournir ; sinon sans en-tête |
| Un prix différent selon le fournisseur ? | Non : un prix par produit |

## 8. Fini quand
- Une demande seule s'ouvre dans la même fenêtre tableau que plusieurs.
- Aucun prix ne se saisit hors de l'écran Produits (hors question de la livraison).
- Changer un prix produit ne modifie aucun montant déjà commandé ou livré (test).
- Rôle sans `Prices.View` et synchronisation mobile : aucun prix (test).
- Le total affiché avant commande est égal au total du bon imprimé (test).
