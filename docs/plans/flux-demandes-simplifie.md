# Plan : flux des demandes simplifié

**Date :** 2026-11-27 · **Statut :** lots 0 à 5 réalisés · **Complète :** `demandes-materiaux-livraisons.md`

## 1. Problème
- 4 pages pour un seul flux (Demandes, À valider, À commander, Livraisons), plus Suivi.
- Une demande = un seul produit : 5 produits = 5 numéros `DEM`.
- La commande groupée envoie N commandes une par une, sans bon commun (réussite partielle possible).

## 2. Cible
- Menu « Approvisionnement » : **Demandes** + **Suivi** (inchangé).
- Demande = **un en-tête + des lignes**.
- Commande = **cocher des lignes → « Commander » → choisir le fournisseur** → un bon de commande.

### Page unique « Demandes »
```
Demandes                                                    [+ Nouvelle demande]
[À valider 4] [À commander 7] [En livraison 3] [À réceptionner 1] [Terminées] [Bons de livraison]
Chantier [..]  Urgence [..]  Recherche [..]  [En retard 2]

▼ DEM-014 · École UV18 · pour le 30/11/2026 · Urgente · demandeur
   [x] L1  Ciment CPJ 42,5    300 sacs   Validée     [Commander]
   [x] L2  Rond HA Ø12        3,5 T      Validée     [Commander]
   [ ] L3  Sable              24 m³      Demandée    [Valider]
► DEM-015 · …

2 lignes sélectionnées                                      [Commander (2)]
```

| Onglet | Statuts | Action principale de la ligne | Vue serveur existante |
|---|---|---|---|
| À valider | Demandée | Valider (Refuser, autre quantité) | `toApprove` |
| À commander | Validée | Commander | `toOrder` |
| En livraison | Commandée, Livrée partiellement | Saisir la livraison | `expected` |
| À réceptionner | Livrée | Réceptionner | `toReceive` |
| Terminées | Réceptionnée, Refusée, Annulée, archivées | Archiver | `received`, `closed`, `archived` |
| Bons de livraison | liste `LIV` actuelle (dont non rattachées) | Rattacher, corriger | liste des livraisons |

- Onglet ouvert par défaut selon le rôle : conducteur → À valider ; Achats → À commander ; chef de chantier → À réceptionner.
- Une action non autorisée n'est pas affichée (règle actuelle, `requestActions.ts`).
- Anciennes adresses (`/materials/to-approve`, `to-order`) redirigées vers l'onglet.

### Réalisé au lot 1 (diffère du schéma ci-dessus)
- La liste reste **une ligne par demande** : le regroupement en-tête + lignes vient au lot 3.
- Deux onglets de plus : **À suivre** (tout l'en cours, par défaut pour chef d'équipe et Direction) et **En retard** (compteur orange).
- `/materials/deliveries` est conservée : c'est l'adresse de l'onglet « Bons de livraison ».
- Tous les rôles qui voient les demandes voient tous les onglets, **en lecture seule** sans le droit d'agir. Avant, « À valider » et « À commander » affichaient « Accès non autorisé ».
- Après une création, l'écran passe à « À suivre » si l'onglet ouvert ne montre pas la nouvelle demande.
- Colonne des actions figée à droite (à gauche en arabe) ; « Autre quantité » et « Refuser » dans le menu « … ».

## 3. En-tête + lignes
**Principe : ne rien casser.** La demande actuelle devient la **ligne** ; on ajoute seulement un en-tête.

| En-tête (nouveau) | Ligne (`MaterialRequest` actuelle) |
|---|---|
| N° `DEM-nnn`, chantier, demandeur, date de création | N° de ligne, produit, quantité, unité |
| Zone, date de besoin, urgence (valeurs par défaut) | Zone, date, urgence (modifiables par ligne), remarque |
| Remarque générale, `clientId` | `clientId`, **statut**, reçu, commande, livraisons |

- Le statut reste **par ligne** (deux lignes peuvent aller chez deux fournisseurs). L'en-tête affiche un résumé calculé (« 2 à commander · 1 à valider »).
- Valider ou refuser : toute la demande d'un geste, ou ligne par ligne.
- Migration : chaque demande existante devient un en-tête d'une ligne, même numéro.
- Mobile ancien : une demande envoyée sans en-tête en reçoit un automatiquement (compatibilité).

### Réalisé au lot 3 (ADR 0019)
- L'en-tête porte numéro et remarque générale ; zone, date et urgence se recopient d'une ligne à l'autre à la saisie.
- Lignes numérotées `DEM-014`, `DEM-014/02`, `DEM-014/03`.
- Web : « Ajouter un autre produit », produits récents, liste groupée avec résumé, « Valider / Refuser les N lignes », fiche avec les autres lignes.
- Mobile : « Envoyer et ajouter un produit à la demande » ; la fiche montre les autres produits. Pas de remarque générale sur le mobile.
- Une ligne ne s'ajoute pas sur le web à une demande déjà créée.

## 4. Bon de commande
- Nouvelle entité `PurchaseOrder` : `BC-nnn` par chantier, fournisseur, date complète, livraison prévue, remarque, créateur.
- `MaterialOrder` actuelle devient la ligne du bon (prix, montant par ligne). Anciennes commandes : sans bon.
- Endpoint : `POST /api/v1/sites/{siteId}/purchase-orders` (`clientId`, fournisseur, dates, lignes `{requestId, unitPrice}`).
  - **Tout ou rien**, idempotent ; les lignes refusées sont listées avec leur motif.
- Sélection sur plusieurs chantiers : **un bon par chantier**, annoncé avant validation.
- Prix et montants : calculés par le serveur, `Prices.View` seulement, jamais synchronisés (ADR 0012).
- Web : `GroupOrderModal` réutilisée ; « Commander » sur une ligne ouvre la même fenêtre.
- Hors périmètre : partager la quantité d'une ligne entre deux fournisseurs ; un bon de livraison à plusieurs lignes.

### Réalisé au lot 2 (ADR 0018)
- L'en-tête du bon porte numéro, fournisseur et date ; livraison prévue et remarque restent sur chaque ligne.
- « Commander » sur une seule ligne garde sa fenêtre ; elle crée aussi un bon.
- Les anciennes commandes restent sans numéro.
- Numéro `BC` non encore affiché sur le mobile.

## 5. Gestion des statuts (CRUD)
Les 8 statuts pilotent le calcul des livraisons, les droits et la synchronisation : ils **ne se créent ni ne se suppriment**.

| Élément | Créer | Modifier | Supprimer | Effet sur les règles |
|---|---|---|---|---|
| Statut système (8) | non | libellé FR/AR, couleur, ordre | non | inchangé |
| Sous-statut libre (« Devis demandé », « Camion en route ») | oui | oui | oui (désactivé s'il est utilisé) | aucun |

- Un sous-statut est rattaché à un statut système, posé à la main sur une ligne, effacé quand le statut système change, tracé dans l'historique.
- Page « Statuts » dans Catalogue, Admin seulement ; liste globale synchronisée comme les produits.
- Variante écartée : statuts entièrement libres (réécriture du calcul, des droits et du mobile ; ADR obligatoire).

### Réalisé au lot 4 (ADR 0020)
- Page « Statuts des demandes » (Catalogue, Admin) : libellé FR/AR et couleur des 8 statuts, sous-statuts libres.
- Le sous-statut se pose sur la fiche d'une ligne (Conducteur, Achats, Chef de chantier, Admin) et s'efface au changement de statut.
- L'ordre des 8 statuts système n'est pas modifiable (il suit le flux).
- Mobile : affiche sous-statut et libellés choisis ; ne les pose pas et n'applique pas les couleurs.

## 6. Aides pour faciliter le flux
| N° | Aide | Gain | Taille | Avis |
|---|---|---|---|---|
| A1 | **Un seul bouton principal par ligne** selon le statut | plus d'hésitation | S | Lot 1 |
| A2 | Compteurs sur les onglets, retards et « Bloquante » en tête | priorité visible | S | Lot 1 |
| A3 | **Dernier fournisseur** pré-rempli par produit (prévu CA-MAT-005.2, absent du web) | 1 choix en moins | S | Lot 2 |
| A4 | « Répartir par fournisseur habituel » : plusieurs bons en un clic | achats groupés | M | Lot 5 |
| A5 | Demande **validée d'office** si son auteur a le droit de valider | une étape en moins | S | Lot 5, règle à valider |
| A6 | **« Tout livré »** depuis le bon : quantités pré-remplies, on corrige les écarts | saisie < 30 s | M | Lot 5 |
| A7 | Réception d'office si le chef de chantier saisit une livraison complète et conforme | une étape en moins | S | Lot 5, règle à valider |
| A8 | Dupliquer une demande, modèles (ex. « coulage de dalle ») | plus de ressaisie | M | Lot 5 |
| A9 | Produits récents du chantier en boutons à la saisie | gants, plein soleil | S | Lot 3 |
| A10 | Bon de commande imprimable (FR/AR) et partage au fournisseur | plus de recopie | M | Lot 5 |

### Réalisé au lot 5 (ADR 0021)
- A4 (web) : « Répartir par fournisseur habituel ».
- A5 et A7 (serveur) : validation et réception d'office.
- A6 : « Tout livré » depuis la page du bon (web) et depuis « À recevoir » (mobile, hors ligne).
- A8 : « Dupliquer » (web et mobile) ; modèles de demande (web seul).
- A10 (web) : page du bon, impression FR/AR, envoi par WhatsApp ou copie, sans prix.
- Mobile : numéro `BC` affiché ; après la mise à jour, tout se relit à la prochaine synchronisation.

## 7. Découpage
| Lot | Contenu | Parties | Base de données | Taille |
|---|---|---|---|---|
| 0 | Committer le travail en cours (plus de 200 fichiers non commités) | dépôt | non | S |
| 1 | Page unique à onglets + A1, A2 | **web seul** (compteurs : total de chaque vue) | non | M |
| 2 | Bon de commande + A3 | backend, web | migration | M |
| 3 | En-tête + lignes + A9 | backend, web, mobile (base locale, synchro) | migration | L |
| 4 | CRUD des statuts | backend, web, mobile | migration | M |
| 5 | Aides retenues (A4 à A8, A10) | selon l'aide | selon | M |

- Ordre : le lot 1 soulage tout de suite ; le lot 2 ne dépend pas du lot 3.
- Avant les lots 2 à 4 : **ADR 0018** (en-tête, bon de commande, sous-statuts) ; l'expert métier révise H-MAT-01, H-MAT-03, H-MAT-20 et ajoute `BC` à la numérotation.
- Chaîne par lot : expert-metier → architecte → backend → web ∥ mobile → QA ∥ revue.

## 8. Risques
| Risque | Parade |
|---|---|
| Saisies hors ligne en attente pendant la migration (lot 3) | en-tête créé par le serveur ; test avec une file de l'ancienne version |
| Fuite de prix par le bon de commande | même projection `CommercialProjection`, test des rôles terrain |
| Numéros `BC` en double | numérotation serveur existante, test de concurrence |
| Tests web actuels (`toApprove`, `toOrder`, e2e) cassés par la page unique | réécrits dans le lot 1 |

## 9. Fini quand
- Menu : Demandes et Suivi seulement ; tout le flux se fait depuis Demandes.
- 3 lignes de 2 demandes commandées chez un fournisseur en **3 gestes** après la sélection, avec un seul `BC`.
- Une demande de 3 produits saisie hors ligne n'a qu'un numéro `DEM`, sans doublon après renvoi.
