# Catalogue des codes d'erreur

**Tenu par :** backend-dotnet (créé par architecte-chantier, 2026-11-24). Tout nouveau `code` s'ajoute ici **et** dans `ErrorCodes` + `ErrorCatalog` (serveur) **et** dans les fichiers de traduction web (`libs/i18n/.../errors.json`, FR + AR) et mobile (ARB `errors_*`).
Un code existant ne change jamais de sens ni de nom (contrat versionné). **Contrôlé par test** (`ErrorCatalogTests`) : chaque code de `ErrorCodes` a une entrée du catalogue serveur et une ligne ci-dessous avec le même statut HTTP, et inversement.
Le schéma `ProblemDetails` du fichier généré (`docs/api/openapi.json`) décrit cette réponse ; `code` y est une **chaîne ouverte** (un client ignore un code inconnu et affiche `title`). Chaque route documente aussi `429` (`TROP_DE_REQUETES`) et `500` (`ERREUR_INTERNE`), et `401` et `403` si elle est protégée.

Format de réponse (RFC 9457) :
```json
{ "type": "https://chantier.local/errors/zone-existante", "title": "Zone déjà existante", "status": 422,
  "detail": "Une zone identique existe déjà sur ce chantier.", "code": "ZONE_EXISTANTE", "traceId": "00-4bf9…" }
```
Pour `VALIDATION` : champ `errors` = `{ "block": ["Le bloc est obligatoire."] }`. Pour `CONFLIT_VERSION` : champ `current` = état courant de la ressource.
Aucun message d'erreur ne contient de nom, d'identifiant de connexion ni de téléphone (CA-017.2).

| Code | HTTP | Cas | Socle (« oui ») ou lot |
|---|---|---|---|
| `VALIDATION` | 400 | Corps ou paramètres invalides (détail par champ) | oui |
| `DATE_INVALIDE` | 400 | Date incomplète ou impossible (ex. `../08/2026`) | oui (date d'ODS) |
| `QUANTITE_INVALIDE` | 422 | Quantité ≤ 0 (au socle : délai en jours ≤ 0) | oui |
| `CURSEUR_INVALIDE` | 400 | Curseur de synchronisation illisible | oui |
| `NON_AUTHENTIFIE` | 401 | Jeton ou cookie absent, invalide ou expiré | oui |
| `IDENTIFIANTS_INVALIDES` | 401 | Identifiant ou mot de passe faux, **ou compte désactivé** (message identique) | oui |
| `REFRESH_INVALIDE` | 401 | Jeton de rafraîchissement expiré, révoqué ou réutilisé | oui |
| `ACCES_RETIRE` | 401 | Compte désactivé alors qu'une session existait : le mobile efface les données chantier | oui |
| `INTERDIT` | 403 | Rôle sans la permission sur une ressource visible | oui |
| `INTROUVABLE` | 404 | Ressource absente **ou chantier non affecté** (réponse identique) | oui |
| `CONFLIT_VERSION` | 409 | `version` envoyée différente de la version courante | oui |
| `LOT_TROP_GRAND` | 413 | Lot de synchronisation trop volumineux : plus de 100 opérations, ou corps de plus de 1 Mo. Rien n'est écrit | oui |
| `CODE_CHANTIER_EXISTANT` | 422 | Code de chantier déjà utilisé | oui |
| `ZONE_EXISTANTE` | 422 | Même (bloc, cote, local) déjà présent sur le chantier | oui |
| `CHANTIER_ARCHIVE` | 422 | Saisie sur un chantier archivé | oui |
| `COMPTE_DESACTIVE` | 422 | Affectation d'un compte désactivé | oui |
| `MOT_DE_PASSE_FAIBLE` | 422 | Mot de passe non conforme à la politique | oui |
| `ENTITE_NON_SYNCHRONISABLE` | (résultat de push) | Entité sans handler de synchronisation, ou opération autre que `create` sur une zone : le résultat de l'opération est `rejected` avec ce `code` (la réponse du lot reste 200) | oui |
| `TROP_D_ESSAIS` | 429 | 5 échecs de connexion sur un même identifiant en 15 min (existant ou non), `Retry-After` | oui |
| `MOT_DE_PASSE_A_CHANGER` | 403 | Mot de passe provisoire : tout est refusé, sauf `GET /auth/me`, `PUT /auth/me/language`, `POST /auth/change-password` et `POST /auth/logout`, tant que l'utilisateur n'a pas choisi le sien (CA-001.7). Ajouté par B3 (additif) | oui |
| `TROP_DE_REQUETES` | 429 | Limite de débit dépassée : générale (300 / min par utilisateur ou IP) ou politique « auth » (10 / 5 min par couple adresse + identifiant sur `login` et `refresh`), avec `Retry-After`. Distinct de `TROP_D_ESSAIS`, qui ne concerne que les 5 échecs de connexion d'un identifiant | oui |
| `ERREUR_INTERNE` | 500 | Erreur inattendue (aucun détail technique renvoyé) | oui |
| `ERREUR_TEMPORAIRE` | 503 | Échec momentané de la base (interblocage resté sans solution après les rejeux du serveur, délai SQL dépassé) : **rien n'a été enregistré**, la même requête peut être renvoyée telle quelle (idempotente par `clientId`) ; `Retry-After: 1`. En synchronisation : résultat d'opération `retry` avec ce `code`. Ajouté par la correction R2-01 (additif) | oui |
| `UNITE_OBLIGATOIRE` | 422 | Quantité sans unité (demande, livraison). Utilisé par le lot demandes de matériaux | demandes |
| `UNITES_INCOMPATIBLES` | 422 | Unité de livraison non convertible vers l'unité de la commande (m³ ↔ T, L ↔ kg, `sac` sans masse de sac) ; unité d'un produit libre rattaché non autorisée par le produit du catalogue. Utilisé par le lot demandes de matériaux | demandes |
| `TRANSITION_INTERDITE` | 422 | Changement de statut ou action impossible dans l'état actuel (valider une demande refusée, réceptionner une demande non livrée, archiver une demande ouverte, annuler une commande qui a une livraison, solder sans livraison, modifier une demande livrée ou close). Utilisé par le lot demandes de matériaux | demandes |
| `EXPRESSION_INVALIDE` | 422 | Expression de métré invalide (skill `metier-chantier`) | non : lot situations et métrés ; messages FR/AR quand même fournis (CA-014.9) |
| `DEMANDE_VERROUILLEE` | 422 | Produit, quantité ou unité d'une demande déjà validée : plus modifiables (annuler et recréer). « Demande validée : la quantité et le produit ne se modifient plus. Annulez-la et créez-en une nouvelle. » | demandes |
| `DEMANDE_NON_OUVERTE` | 422 | Rattacher, corriger ou annuler une livraison sur une demande Refusée, Annulée ou Réceptionnée, ou rattacher à une demande non encore validée (hors création d'une livraison, qui n'est jamais refusée : elle est enregistrée « non rattachée ») | demandes |
| `COMMANDE_EXISTANTE` | 422 | Demande déjà commandée avec un autre `clientId` (même `clientId` : renvoi idempotent, 200) | demandes |
| `PRODUIT_DIFFERENT` | 422 | Le produit de la livraison n'est pas celui de la demande | demandes |
| `QUANTITE_ENTIERE_REQUISE` | 422 | Unité `sac` ou `u` avec une décimale (« Nombre entier requis ») | demandes |
| `UNITE_NON_AUTORISEE` | 422 | Unité absente de la liste des unités autorisées du produit du catalogue | demandes |
| `MASSE_SAC_OBLIGATOIRE` | 422 | Produit dont l'unité `sac` est autorisée mais sans masse de sac | demandes |
| `PRODUIT_EXISTANT` | 422 | Nom de produit déjà présent (la casse, les accents et les espaces ne comptent pas) | demandes |
| `FOURNISSEUR_EXISTANT` | 422 | Nom de fournisseur déjà présent | demandes |
| `PRODUIT_INACTIF` | 422 | Nouvelle demande ou livraison sur un produit désactivé | demandes |
| `FOURNISSEUR_INACTIF` | 422 | Nouvelle commande ou livraison avec un fournisseur désactivé | demandes |
| `BON_DE_COMMANDE_PARTAGE` | 422 | Changer le fournisseur d'une commande dont le bon (BC) regroupe d'autres demandes | demandes |
| `PRIX_PRODUIT_MANQUANT` | 422 | Commander un produit dont la fiche n'a pas de prix pour l'unité de la demande | demandes |
| `PRODUIT_HORS_CATALOGUE` | 422 | Commander une demande au nom libre : la rattacher d'abord au catalogue | demandes |
| `PRIX_MODIFIE` | 422 | Le montant a changé depuis l'aperçu (`expectedAmount`) | demandes |
| `ZONE_HORS_CHANTIER` | 422 | La zone n'appartient pas à ce chantier (ou n'existe pas) : « Cette zone n'appartient pas à ce chantier » | demandes |
| `LIVRAISON_DEJA_RATTACHEE` | 422 | Rattacher une livraison déjà rattachée à une autre demande (une livraison sert une seule demande) | demandes |
| `PHOTOS_TROP_NOMBREUSES` | 422 | Plus de 5 photos pour une livraison (`Materials:MaxPhotosPerDelivery`) ou pour une dépense de caisse (`Cash:MaxPhotosPerExpense`) | demandes, caisse |
| `PHOTO_DEJA_ENVOYEE` | 409 | Contenu différent envoyé pour une photo dont le binaire est déjà reçu (même contenu : 200 sans effet) | demandes |
| `FICHIER_TROP_GROS` | 413 | Image de plus de `Storage:MaxPhotoBytes` (5 Mo par défaut) | demandes |
| `TYPE_FICHIER_REFUSE` | 415 | Fichier qui n'est pas un JPEG valide (octets magiques ou structure) | demandes |
| `IDENTIFIANT_EXISTANT` | 422 | Identifiant de connexion déjà utilisé (casse ignorée) | administration |
| `DERNIER_ADMINISTRATEUR` | 422 | Désactiver ou rétrograder le dernier administrateur actif | administration |
| `ROLE_EXISTANT` | 422 | Nom de rôle déjà utilisé | administration |
| `ROLE_VERROUILLE` | 422 | Modifier les droits du rôle Admin | administration |
| `SOUS_STATUT_EXISTANT` | 422 | Nom de sous-statut déjà utilisé pour ce statut système | statuts |
| `SOUS_STATUT_UTILISE` | 422 | Supprimer un sous-statut porté par une demande : le désactiver | statuts |
| `SOUS_STATUT_INCOMPATIBLE` | 422 | Sous-statut d'un autre statut que celui de la demande | statuts |
| `SOUS_STATUT_INACTIF` | 422 | Poser un sous-statut désactivé | statuts |
| `MODELE_EXISTANT` | 422 | Nom de modèle de demande déjà utilisé (casse, accents et espaces ignorés) | modèles |
| `TYPE_LOCAL_EXISTANT` | 422 | Nom de type de local déjà utilisé (casse, accents et espaces ignorés) | administration |
| `UNITE_EXISTANTE` | 422 | Nom d'unité déjà utilisé (casse, accents et espaces ignorés) | administration |
| `TYPE_LOCAL_UTILISE` | 422 | Supprimer un type de départ ou utilisé par une zone ; désactiver « Autre » | administration |
| `TYPE_OUVRAGE_EXISTANT` | 422 | Nom de type d'ouvrage déjà utilisé (casse, accents et espaces ignorés) | administration |
| `TYPE_OUVRAGE_UTILISE` | 422 | Supprimer un type de départ ou utilisé par un chantier ; désactiver « Autre » | administration |
| `PRIX_UNITE_EXISTANT` | 422 | L'unité a déjà un prix par défaut | paie |
| `METIER_EXISTANT` | 422 | Nom de métier déjà utilisé (casse, accents et espaces ignorés) | administration |
| `METIER_INACTIF` | 422 | Attribuer un métier désactivé | administration |
| `TIERS_INACTIF` | 422 | Affecter une personne désactivée à un chantier | administration |
| `OUVRIER_NON_AFFECTE` | 422 | Tâche confiée à une personne non affectée au chantier, par un utilisateur sans le droit d'affecter (sinon elle est affectée d'office) ; dépense payée à une personne qui n'est pas sur le chantier de la caisse à la date de la dépense | tâches, caisse |
| `METIER_NON_ATTRIBUE` | 422 | Tâche dans un métier que la personne n'a pas | tâches |
| `ZONE_ARCHIVEE` | 422 | Nouvelle tâche sur une zone archivée | tâches |
| `ZONE_UTILISEE` | 422 | Suppression d'une zone (ou d'une de ses sous-zones) déjà utilisée par une tâche ou une demande : l'archiver à la place | zones |
| `TACHE_VERROUILLEE` | 422 | Modifier une tâche réceptionnée ou annulée | tâches |
| `TACHE_DEJA_PAYEE` | 422 | Modification ou annulation d'une tâche qui est sur une fiche de paie | tâches |
| `PAIE_NON_CONFIGUREE` | 422 | Fiche demandée pour une personne dont la paie n'est pas réglée | paie |
| `POURCENTAGE_INVALIDE` | 422 | Parts payées d'une tâche au-dessus de son avancement, ou avancement saisi sous la part déjà sur une fiche | paie, tâches |
| `TARIF_MANQUANT` | 422 | Tâche à payer sans prix unitaire pour son métier et son unité | paie |
| `FICHE_PAYEE` | 422 | Modification ou suppression d'une fiche de paie payée | paie |
| `MONTANT_INVALIDE` | 422 | Retenues supérieures au montant dû (net négatif) | paie |
| `CAISSE_DEJA_OUVERTE` | 422 | Une caisse est déjà ouverte pour ce chef sur ce chantier | caisse |
| `CHEF_NON_AFFECTE` | 422 | Ouvrir une caisse à un chef non affecté au chantier | caisse |
| `CATEGORIE_EXISTANTE` | 422 | Nom de catégorie de dépense déjà utilisé (casse, accents et espaces ignorés) | caisse |
| `CATEGORIE_SYSTEME` | 422 | Désactiver « Avance ouvrier » ou lui retirer l'obligation de personne | caisse |
| `CAISSE_OUVERTE_SUR_CHANTIER` | 422 | Retrait d'affectation, changement de rôle ou archivage bloqué par une caisse ouverte ; `errors.cashBoxes` liste les caisses (`CH-ECO-UV18 / CAI-001`) | caisse |
| `CAISSE_CLOTUREE` | 422 | Écriture sur une caisse clôturée (sauf l'envoi du fichier d'une photo déjà déclarée) | caisse |
| `TITULAIRE_DESACTIVE` | 422 | Alimenter la caisse d'un titulaire dont le compte est désactivé | caisse |
| `JUSTIFICATIF_OU_MOTIF_OBLIGATOIRE` | 422 | Dépense sans photo ni motif « sans reçu », ou retrait de la dernière photo d'une dépense sans motif | caisse |
| `AUTO_CONTROLE_INTERDIT` | 422 | Contrôler une dépense de sa propre caisse, ou confirmer sa propre remise | caisse |
| `CLOTURE_IMPOSSIBLE` | 422 | Clôture refusée : solde non nul, remise à confirmer ou dépense à contrôler ; `errors` : `balance`, `pendingTransfers`, `expensesToControl` | caisse |
| `MONTANT_SUPERIEUR_AU_DISPONIBLE` | 422 | Restitution supérieure au disponible de la caisse | caisse |

**Remarques sur la caisse** (`docs/api/caisse-chef-chantier.md`) :
- Montant vide, nul, négatif ou à plus de 2 décimales : 400 `VALIDATION` (`errors.amount`), jamais d'arrondi. Date absente ou future : 400 `DATE_INVALIDE` (`errors.date`).
- Une caisse invisible (celle d'un autre chef, d'un chantier non affecté) répond 404 `INTROUVABLE`, comme une caisse inexistante.
- Textes français et arabes de départ : `docs/metier/caisse-chef-chantier.md`, section « Messages » (à faire relire, Q-CAI-12).

**Remarques sur le lot demandes de matériaux** (`docs/api/demandes-materiaux-livraisons.md`) :
- Un motif manquant (refus, annulation, solde, réserve) ou « Autre » sans remarque est une erreur de validation : 400 `VALIDATION` avec `errors.reasonCode` / `errors.reasonNote`. Aucun code dédié.
- Une date de livraison ou de commande dans le futur : 400 `DATE_INVALIDE` avec le message du champ dans `errors` (« La date de livraison ne peut pas être dans le futur ») ; les clients affichent ce message de champ quand il existe, sinon le texte traduit du code.
- Dans une réponse de **push**, `DEMANDE_VERROUILLEE`, `DEMANDE_NON_OUVERTE`, `TRANSITION_INTERDITE` et `CONFLIT_VERSION` accompagnent un résultat `conflict` (l'état du serveur a changé, ADR 0011) ; les autres codes accompagnent un résultat `rejected`.
- Chaque nouveau code a ses textes FR et AR côté web (`libs/i18n/.../errors.json`) et mobile (ARB `errors_*`) ; textes FR et AR de départ : `docs/metier/demandes-materiaux-livraisons.md`, section « Messages » (à faire relire, H-MAT-24).
