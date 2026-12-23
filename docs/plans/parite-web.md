# Plan : parité web — tout ce que fait le mobile existe aussi dans le back-office

Décision de l'utilisateur, 2026-12-23. Pendant de la règle n°2 (« tout ce qui existe existe aussi sur mobile »).
**Statut : analyse faite, rien n'est implémenté. Plan à valider avant le code.**

## Méthode (reproductible)
1. Appels d'API utilisés par le mobile : clients générés (`chantier-mobile/lib/core/api/generated`) + appels directs `_http`.
2. Pour chacun, l'opération équivalente du client web (`chantier-frontend/libs/api-core/src/generated/chantierApi.ts`)
   et **sa présence dans un écran du back-office** (hook `use<Opération>Query|Mutation` hors code généré et hors tests).
3. Écrans du mobile (`chantier-mobile/lib/features/*`) comparés aux sections du web (`apps/chantier-back-office/src/features/*`).

## Résultat
**Niveau API : parité complète.** Sur les 46 opérations REST utilisées par le mobile, 42 sont utilisées dans des écrans web.
Les 4 autres sont techniques et n'ont pas à exister dans un écran : `POST /auth/refresh` (géré par la bibliothèque d'authentification),
`GET /sync/changes` et `POST /sync/push` (synchronisation hors ligne, propre au mobile), `GET /tiers/{id}` (le mobile s'en sert pour lire la version avant une modification ; le web a déjà la ligne en main).

Les saisies hors ligne du mobile (demandes, livraisons, pointage, caisse, zones, chantiers, produits, fournisseurs, photos) passent par `POST /sync/push` ;
leurs équivalents REST existent et sont utilisés par le web (demandes, livraisons, pointage, caisse, zones, chantiers, catalogue, photos).

| Domaine mobile | Écran(s) mobile | Équivalent web | Verdict |
|---|---|---|---|
| Connexion, mot de passe, langue fr/ar | login, change_password, settings | Authentification, changement de mot de passe, bascule de langue (en-tête) | OK |
| Chantiers, zones (créer, structure, dupliquer, modifier, supprimer) | sites, zones, add_zone, zone_*_sheet | `sites/` : ZoneForm, ZoneStructureModal, ZoneDuplicateModal, ZonesByBlock | OK |
| Types de local | room_type_sheet | `RoomTypes` | OK |
| Ouvriers (annuaire, créer, modifier, affecter, retirer) | workers, new_worker_sheet | `tiers/` + `SiteWorkersPanel` | OK |
| Travaux (créer par zones, démarrer, avancement, terminer, réceptionner, annuler, rapport) | tasks, task_form_sheet | `works/` : Tasks, TaskFormModal (plusieurs zones), TaskProgress/Complete, WorkReport | OK |
| Pointage | attendance, attendance_month | `attendance/` | OK |
| Demandes de matériaux (créer, modifier, approuver, refuser, annuler, solder) | requests, approvals, request_* | `materials/` : Requests, ToApprove, RequestForm | OK |
| Livraisons et réception | deliveries, delivery_*, to_receive, to_reception | `materials/` : Deliveries, ReceiveDialog, FollowUp | OK |
| Caisse (dépenses, restitution, virements, contrôle direction, suivi) | cash_* | `cash/` : ExpenseForm, ReturnForm, TransferCard, ToControl, Holders, BoxLedger | OK |
| Unités | units | `catalog/` Units | OK |
| Envois en attente, conflits, à vérifier | sync_queue/* | — | **Sans objet** : le web est en ligne, l'erreur s'affiche tout de suite |

## Écarts constatés (à faire)
| # | Écart | Mobile | Web | Priorité |
|---|---|---|---|---|
| W-1 | Appeler un numéro d'un clic | `PhoneCallButton` (ouvrier, fournisseur) | aucun lien `tel:` | Faible |

C'est le seul écart vérifié. L'analyse automatique ne voit pas les détails d'un formulaire (champ absent, filtre manquant, libellé) : voir W-2.

## Plan
| Lot | Tâche | Agent | Livrable | Fait quand |
|---|---|---|---|---|
| P0 | Règle n°3 « parité web » dans `CLAUDE.md` et dans le skill `fonctionnalite` | orchestrateur | fichiers modifiés | règle écrite (fait avec ce plan) |
| W-1 | Lien `tel:` sur les numéros affichés (ouvriers, fournisseurs, détenteurs de caisse), sans afficher le numéro à un rôle sans `TierPhoneView`/`SupplierPhoneView` | frontend-react | composant partagé + 2 tests | clic appelle sur téléphone, invisible sans droit |
| W-2 | Audit écran par écran des **champs et actions** (mobile contre web) pour : zone (création et structure), ouvrier, tâche, demande, livraison, dépense de caisse, pointage. Tableau « champ / action : mobile, web ». | expert-metier-chantier (lecture) puis frontend-react | `docs/qa/parite-web-champs.md` | tous les écarts listés avec décision |
| W-3 | Corriger les écarts de W-2 retenus | frontend-react (+ backend si l'API manque un champ) | code + tests | critères de W-2 verts |
| W-4 | Test de non-régression : test qui compare la liste des opérations du mobile avec celles utilisées par le web et échoue si un écart non listé apparaît | qa-tests | script dans `scripts/` et lancé en CI | échoue quand on ajoute une opération mobile sans équivalent web |

Ordre : P0 → W-2 (sans modifier le code) → décision sur la liste → W-1 et W-3 → W-4.

## Décisions à prendre
- W-1 : utile sur le web (ordinateur) ou seulement en navigateur de téléphone ? Par défaut : oui, discret.
- Les fonctions qui n'existent que sur le web ne sont pas dans ce plan ; elles relèvent de la règle n°2 (voir ci-dessous).

## Pour mémoire : web seulement (écart inverse, règle n°2)
Opérations utilisées par le web et jamais par le mobile, par famille (comptage indicatif, les écritures hors ligne du mobile passent par `/sync/push`) :
paie (`payroll`, 15), administration des comptes et rôles (`users`, `roles`), statuts de demandes et modèles (`request-statuses`, `request-templates`),
catalogue (modification des produits et fournisseurs), types de chantier, métiers, bons de commande (`order-suggestions`), prix unitaires.
Ce chantier-là est une analyse à part, à lancer sur demande.
