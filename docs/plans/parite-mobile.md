# Plan : parité mobile — tout ce que fait le web existe aussi sur téléphone, avec les mêmes rôles

Décision de l'utilisateur, 2026-12-26 (rappel de la règle n°2, étendu aux droits). **Statut : analyse faite, plan à valider avant le code.**
Chaque lot suit la règle : écran/formulaire mobile + libellés fr/ar + **mêmes droits que le web** (`user.can(...)`, cf. `RolePermissionMatrix.cs`) + tests.
En ligne seulement (comme les écrans d'équipe) pour l'administration et les données de référence.

## Écarts (fonctions web absentes du mobile)
| Lot | Fonction web | Droit (rôles) | Priorité |
|---|---|---|---|
| M-1 | ~~Caisse : alimenter, clôturer, seuil, restitution constatée, annuler/contester une remise, avances~~ **Fait 2026-12-26** (fiche de caisse de la direction + « Avances du mois »). Date envoyée en `yyyy-MM-dd` par le client HTTP (le client généré enverrait un ISO refusé) | `CashBoxes.Manage` (Admin, Direction) | Fait |
| M-2 | ~~Bons de commande : à commander, commande groupée ou répartie par fournisseur, bon créé, fiche du bon (copier / WhatsApp), modifier et annuler la commande d'une demande~~ **Fait 2026-12-26** (en ligne seulement). Droits : `Orders.Create/Update/Cancel` (Admin, Achats), prix et n° de bon externe avec `Prices.View`. Écart restant : « Tout livré » depuis le bon et totaux « à commander » du suivi (lot suivant) | Achats, Admin | Fait (reste : voir écart) |
| M-3 | ~~Chantiers : créer/modifier/archiver/restaurer un chantier, personnes affectées (affecter/retirer), types d'ouvrage (ajouter, renommer, désactiver, supprimer)~~ **Fait 2026-12-26** (en ligne seulement ; droits `Sites.Create/Update/Delete`, `SiteMembers.Update`, `Users.View` pour choisir un compte, `SiteTypes.*`, montant du marché avec `ContractAmount.View`). Écart : wilaya et maître d'ouvrage du dernier chantier non préremplis à la création | `Sites.*`, `SiteMembers.*` | Fait |
| M-4 | ~~Catalogue : produits (créer, modifier, désactiver, prix par unité, filtre « sans prix ») et fournisseurs (créer, modifier, désactiver, produits fournis)~~ **Fait 2026-12-26** (en ligne seulement, depuis Paramètres). Gérer un produit demande aussi `Prices.View`, comme le web ; téléphone avec `SupplierPhone.View`. Les unités de mesure existaient déjà ; les prix unitaires de paie sont en M-6. Défaut serveur connu (web et mobile) : modifier un fournisseur sans `SupplierPhone.View`, ou un chantier sans `ContractAmount.View`, efface la valeur ; seuls des rôles personnalisés sont concernés | `Products.*`, `Suppliers.*`, `Prices.View` | Fait |
| M-5 | Demandes : statuts et sous-statuts, modèles de demande | `RequestStatuses.*`, `RequestTemplates.*` | Moyenne |
| M-6 | Paie : fiches de paie, paiement d'un ouvrier, taux unitaires (`payroll/`) | droits Paie (Admin, Direction) | Moyenne |
| M-7 | Administration : utilisateurs et rôles (créer, droits, réinitialiser, activer) | `Users.*`, `Roles.*` (Admin) | Moyenne |
| M-8 | Équipe : métiers (créer/modifier), annuaire des tiers complet | `Trades.*`, `Tiers.*` | Basse (ouvriers déjà faits) |

Déjà à parité (vérifié) : chantiers (lecture), zones, types de local, ouvriers, travaux, pointage, demandes, livraisons, caisse (dépenses, restitution, contrôle, catégories, ouverture), unités.

## Méthode par lot (agents : mobile-flutter, backend si le contrat manque)
1. Client généré existant (`lib/core/api/generated/<domaine>`), droits dans `auth_user.dart`.
2. Écran en ligne + feuille de saisie, libellés ARB fr/ar, message pour chaque code d'erreur (`error_messages.dart`).
3. Tests de widget : action visible seulement avec le droit.
4. Comparer avec le web avant de conclure.

## Test de non-régression (M-0)
Script qui compare les opérations utilisées par le web et celles du mobile et échoue sur un écart non listé ici
(pendant de W-4 de `parite-web.md`).

## Ordre proposé
M-1 → M-2 → M-3 → M-4 → M-5 → M-6 → M-7 → M-8 → M-0. Un lot = un commit, un APK à la fin de chaque deux lots.
