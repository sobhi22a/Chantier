# Plan : caisse par chef de chantier

**Slug :** `caisse-chef-chantier` · **User stories :** `docs/metier/caisse-chef-chantier.md` (v1.2, fait foi) · **Contrat :** `docs/api/caisse-chef-chantier.md` · **ADR :** 0023 à 0026 · **Auteur :** architecte-chantier · **Date :** 2026-12-01 (révisé le même jour après les retours de l'utilisateur) · **Statut :** **passe 1A à développer** ; passes 1B, 2 et 3 planifiées, lancées seulement après les tests de l'utilisateur ; recommandations retenues, à revoir après ces tests

## 1. Résumé
- La direction ouvre une caisse par couple (chef, chantier), l'alimente (web, puis mobile au lot 2), contrôle les dépenses et clôture. Le chef confirme l'argent reçu, saisit ses dépenses avec photo ou motif, même sans réseau, et rend le reste.
- Nouveau module « caisse » (`Cash`) dans l'API existante, dossier `features/cash` sur le web et le mobile. Aucune nouvelle bibliothèque.
- Découpage : **1A** (caisse et saisie, serveur et web), **1B** (contrôle, restitution, clôture), **2** (mobile hors ligne, chef et direction), **3** (comptage, synthèse, exports). **Seule la 1A est développée maintenant.**

## 2. Flux

```mermaid
flowchart TD
    A["Direction ouvre CAI-001 pour un chef et un chantier, avec un montant"] --> B["ALM-001 : à confirmer, solde 0,00"]
    B --> C{"Le chef a reçu ce montant ?"}
    C -- "Non (motif)" --> D["Contestée"] --> E["Direction annule (motif) et ressaisit"] --> B
    C -- "Oui" --> F(["Solde de la caisse"])
    M["Direction alimente : ALM-002<br/>web, ou mobile même sans réseau (lot 2)"] -- "visible par le chef<br/>après synchronisation" --> C
    F --> G["Chef : Dépense ou Avance ouvrier<br/>montant, catégorie, personne si exigée, photo ou motif"]
    G --> H["DEC : Saisie, solde diminué<br/>solde négatif : accepté, marque Dépassement"]
    H -- "Chef : corriger" --> H
    H -- "Chef : annuler, ou mettre sur<br/>une autre caisse (recréée là-bas)" --> N["Annulée : hors de tous les totaux"]
    K -- "Chef : annuler" --> N
    H -. "catégorie avec personne" .-> P["Liste des avances du mois<br/>retenue saisie à la main sur la paie"]
    H --> I{"Contrôle (direction ou délégué,<br/>jamais sa propre dépense)"}
    I -- "Approuver" --> J["Approuvée"]
    I -- "Demander un complément" --> K["À compléter, montant toujours déduit"]
    K -- "Chef complète et renvoie" --> H
    K --> I
    I -- "Rejeter (motif)" --> L["Rejetée : montant remis au solde,<br/>le chef le doit"]
    J -- "Annuler le contrôle (motif)" --> H
    L -- "Annuler le contrôle (motif)" --> H
    F --> R["Chef : RET-001, à confirmer<br/>disponible diminué, solde inchangé"]
    R --> S{"Direction a reçu ?"}
    S -- "Oui" --> F
    S -- "Non (motif)" --> T["Contestée : le chef ou la direction annule"] --> F
    F --> U["Lot 3 : comptage ARR déclaré par le chef"]
    U --> V{"Direction"}
    V -- "Refuser (motif)" --> U
    V -- "Écart : passer en perte ou en gain" --> W["Solde corrigé de l'écart"] --> F
    V -- "Écart : à la charge du chef" --> F
    F --> X{"Solde 0,00, rien à confirmer,<br/>rien à contrôler ?"}
    X -- "Oui" --> Y["Direction clôture : lecture seule"]
    X -- "Non" --> Z["Clôture refusée avec la liste des blocages"]
```

### Statuts (toute autre transition : `TRANSITION_INTERDITE`)
| Objet (code) | Écran | Transitions (qui) |
|---|---|---|
| Caisse `Open`, `Closed` | Ouverte, Clôturée | Open → Closed (direction) |
| Alimentation `AwaitingConfirmation`, `Confirmed`, `Disputed`, `Cancelled` | À confirmer, Confirmée, Contestée, Annulée | À confirmer → Confirmée ou Contestée (titulaire) · À confirmer ou Contestée → Annulée (direction) |
| Restitution (mêmes codes) | idem | À confirmer → Confirmée ou Contestée (direction) · À confirmer → Annulée (titulaire) · Contestée → Annulée (titulaire ou direction) |
| Dépense `Submitted`, `NeedsInfo`, `Approved`, `Rejected`, `Cancelled` | Saisie, À compléter, Approuvée, Rejetée, Annulée | Saisie → Approuvée, À compléter, Rejetée (contrôleur) · À compléter → Saisie (titulaire, « Renvoyer ») · À compléter → Approuvée, Rejetée (contrôleur) · Saisie ou À compléter → Annulée (titulaire) · Approuvée ou Rejetée → Saisie (contrôleur, caisse ouverte) |
| Comptage `Declared`, `Validated`, `Refused`, `Cancelled` (lot 3) | Déclaré, Validé, Refusé, Annulé | Déclaré → Validé, Refusé (direction) · Déclaré → Annulé (titulaire) |

« Direction » = rôles Direction et Admin. Motif obligatoire : voir le tableau « Statuts et droits » de la story.

## 3. Règles d'architecture (ADR 0023)
| # | Règle |
|---|---|
| A-1 | Une seule caisse ouverte par (titulaire, chantier) : index unique filtré. Le chantier et le titulaire d'une caisse ne changent jamais. Titulaire : rôle `ChefChantier`, actif, affecté, chantier non archivé |
| A-2 | **Solde** = alimentations confirmées − restitutions confirmées − dépenses (Saisie + À compléter + Approuvée) + écarts de comptage passés (lot 3). **Disponible** = solde − restitutions à confirmer. `decimal(18,2)`, plus de 2 décimales refusées |
| A-3 | Totaux **stockés sur la caisse**, recalculés en entier depuis les lignes par un seul service (`CashBoxRecalculator`), dans la transaction, sous verrou applicatif de la caisse (modèle `RequestRecalculator`). Règle pure et testable dans `Chantier.Core/Cash` |
| A-4 | `Dépassement` : posé si le solde est négatif juste après la création ou la correction de la dépense ; les autres opérations ne le changent pas |
| A-5 | Ordre des verrous : `site-assign:{siteId}` → `cash-holder:{userId}` → `cash-box:{id}` (identifiants croissants) → compteur de numérotation. Tous pris avant la première écriture, sous `DbTransactions.RunAsync` |
| A-6 | Numéros `CAI`, `ALM`, `DEC`, `RET`, `ARR` **par chantier** (`ISiteNumbering`), affichés `CH-ECO-UV18 / ALM-002` |
| A-7 | Journal : lignes classées par date d'opération puis ordre d'arrivée au serveur, solde après chaque ligne calculé par le serveur (une ligne sans effet garde le solde précédent) |
| A-8 | Aucune suppression physique. Chaque transition et correction écrit un `CashEvent` (qui, quand, ancien et nouveau statut, motif, anciennes valeurs) |
| A-9 | Tant qu'une caisse est ouverte : refus du retrait d'affectation, du changement de rôle et de l'archivage (`CAISSE_OUVERTE_SUR_CHANTIER`). La désactivation du compte reste possible |
| A-10 | Visibilité (ADR 0024) : tout (`CashBoxes.ViewAll`), ou ses caisses sur un chantier affecté, ou les caisses des chantiers affectés avec `CashExpenses.Control`. Sinon 404 |
| A-11 | Montants, bénéficiaires et remarques : jamais dans les journaux techniques |
| A-12 | **Unité de travail : tout ou rien** (voir ci-dessous). Ligne (transfert ou dépense), numéro, historique et totaux de la caisse s'écrivent dans **une seule transaction** |
| A-13 | Une alimentation, d'où qu'elle vienne (web ou mobile), n'est visible du chef qu'**enregistrée sur le serveur** (et synchronisée pour son téléphone). Il confirme **toujours** |
| A-14 | L'ouverture de caisse est fermée par défaut hors développement (`Cash:AllowOpening`, `false` dans `appsettings.json`) : 403 `INTERDIT`. Activée en développement et en préproduction ; en production, geste délibéré après le lot 2 |

### A-12 : unité de travail (aucune classe nouvelle)
Il n'y a pas de classe `UnitOfWork` dans le projet et on n'en crée pas : le `DbContext` d'EF Core est l'unité de travail, `DbTransactions.RunAsync` la frontière transactionnelle, `AppLocks` la mise en file. La transaction seule **ne suffit pas** : en `READ_COMMITTED_SNAPSHOT` (actif), deux écritures simultanées liraient le même ancien solde ; le verrou par caisse reste obligatoire.

Déroulé imposé de toute action de caisse (ouverture, alimentation, confirmation, dépense, correction, annulation, déplacement, puis contrôle, restitution, clôture) :
1. un seul appel `DbTransactions.RunAsync` ;
2. verrous dans l'ordre A-5, **avant** toute lecture qui sert à décider ;
3. relecture, idempotence par `clientId` (renvoi : ressource existante, avant tout contrôle d'état), contrôles ;
4. numéro (`ISiteNumbering`, dans la transaction), ligne et `CashEvent`, `SaveChanges` ;
5. `CashBoxRecalculator` (relit les lignes dans la transaction), `SaveChanges` ;
6. validation. Toute exception annule **tout**, numéro compris.

Interdits : `SaveChanges` hors de cette transaction (dont les écritures directes d'un dépôt Ardalis), second contexte ou seconde connexion, exception avalée, entité créée hors du bloc passé à `RunAsync` (il est rejoué sur interblocage). Le fichier d'une photo, hors base, est écrit avant et supprimé si la transaction échoue (modèle `PhotoService`).

Preuve : voir `CashAtomicityTests` et `CashConcurrencyTests` (§9).

### Cas chiffrés à reprendre tels quels dans les tests
- Story §1 (K1 192 499,50 ; K2 56 249,75 ; total 248 749,25), §2 et §2 bis, §4 bis : serveur.
- §3 (solde provisoire 189 049,50 ; disponible 179 049,50) : mobile.
- §4 (comptage), lot 3 · §5 (avances 9 500,00 ; rappel 8 000,00) · §6 (vue par chef 253 749,25).

## 4. Modèle de données
Entités dans `Chantier.Core/Entities/Cash/`, configurations dans `Persistence/Configurations/CashConfigurations.cs`. Toutes héritent de `BasicEntity`. Montants en `HasPrecision(18, 2)` explicite (la convention par défaut est 18,3). `IHasClientId` apporte `ClientId` **et** `ClientCreatedAt` : à poser dès la 1A sur la caisse, le transfert et la dépense (saisies mobiles du lot 2, sans nouvelle migration).

| Entité | Champs | Index et contraintes | Migration |
|---|---|---|---|
| `CashBox` (`ISiteScoped`, `IHasClientId`) | SiteId, HolderUserId, Number, Status, OpenedOn, ClosedAt?, ClosedBy?, LowBalanceThreshold?, **totaux stockés** : Balance, PendingFundingAmount, PendingReturnAmount, ReceivedAmount, ReturnedAmount, SpentAmount, ToControlCount, ToControlAmount, RejectedAmount, OverdraftCount ; LastHolderOperationAt? | unique (SiteId, Number) ; unique (HolderUserId, SiteId) filtré `Status = 'Open' AND DeletedAt IS NULL` ; unique (SiteId, ClientId) filtré ; (HolderUserId, Status) ; (SiteId, RowVersion) ; RowVersion | 1A |
| `CashTransfer` (`ISiteScoped`, `IHasClientId`) | CashBoxId, SiteId, Kind (`Funding`, `Return`), Number, Amount, Date, PaymentMode (`Cash`, `Cheque`, `BankTransfer`), Reference?(50), Note?(200), Status, ObservedByDirection, DisputeReasonCode?, DisputeNote?, ReceivedAmount?, DecidedAt/By?, CancelReason?, CancelledAt/By? | unique (SiteId, Number) ; unique (SiteId, ClientId) filtré ; (CashBoxId, Status) ; index de synchro | 1A |
| `CashExpense` (`ISiteScoped`, `IHasClientId`) | CashBoxId, SiteId, Number, Amount, Date, CategoryId, TierId?, BeneficiaryName?(100), Note?(200), NoProofReasonCode?, Status, IsOverdraft, PhotoCount, PendingPhotoCount, ReviewReasonCode?, ReviewNote?, ReviewedAt/By?, HolderReply?(200), CancelReasonCode?, CancelNote?, CancelledAt/By?, MovedToExpenseId?, MovedFromExpenseId? | unique (SiteId, Number) ; unique (SiteId, ClientId) filtré ; (CashBoxId, Date) ; (Status, Date) ; (TierId, Date) ; index de synchro | 1A |
| `CashCategory` (globale) | NameFr(100), NameAr?(100), NormalizedName, RequiresPerson, RequiresNote, SystemCode? (`WorkerAdvance`), SortOrder, IsActive | unique NormalizedName ; unique SystemCode filtré ; RowVersion. 10 catégories amorcées par un seeder (modèle `TradeSeeder`), jamais réécrites ; liste et arabe de la story, plus « دفع لعامل أو مقاول ثانوي » pour « Paiement ouvrier ou sous-traitant » (à relire) ; `RequiresNote` pour Divers | 1A |
| `CashEvent` (non synchronisée) | CashBoxId, SubjectType (`Box`, `Transfer`, `Expense`, `Count`), SubjectId, Type, FromStatus?, ToStatus?, ReasonCode?, ReasonNote?, Changes (JSON, comme `MaterialEvent`), Source, ClientCreatedAt? | (SubjectType, SubjectId) ; (CashBoxId) | 1A |
| `CashCount` (non synchronisée) | CashBoxId, SiteId, Number, ClientId, Date, ExpectedAmount, CountedAmount, Difference, HolderNote?, DeclaredByDirection, Status, Treatment? (`Adjust`, `HolderLiable`), DecisionNote?, DecidedAt/By? | unique (SiteId, Number), (SiteId, ClientId) ; unique (CashBoxId) filtré `Status = 'Declared'` | 3 |
| `CashBox`, `CashExpense` (ajouts) | CashBox : AdjustmentAmount, LastCountNumber?, LastCountDate?, LastCountDifference? · CashExpense et CashTransfer : BeforeCountNumber? | | 3 |
| `Photo` (existante, ADR 0025) | `DeliveryId` **nullable**, ajout `CashExpenseId?` | contrainte : exactement un des deux ; index CashExpenseId. Lignes existantes inchangées | 1A |

**Migrations**
- `AddCashBoxes` (1A) : tables ci-dessus, modification de `Photos`, compteurs `CAI`, `ALM`, `DEC`, `RET`, `ARR` pour les chantiers existants (modèle de la fin de `AddPurchaseOrders`). `Down` : échoue avec un message clair s'il existe des photos de dépense (jamais de suppression silencieuse).
- `AddCashCounts` (3) : additive.
- Essai de la migration sur une base contenant déjà des livraisons avec photos : obligatoire (aucune perte).

**Code existant touché** : `NumberPrefixes` (+5, test `SiteNumberTests`) ; `SyncTouch` et `ISyncTouch.TouchLinesAsync(siteId, userId)` (les tables de caisse ne sont touchées que pour **le titulaire affecté**) ; `SiteMemberService.RemoveAsync`, `SiteService.ArchiveAsync` (transaction + verrou), `UserAdminService.UpdateAsync` ; `PhotoService`, `PhotoBySiteAndIdSpecification`, `PhotoSyncSource`, `PhotoMaintenance`, `SyncTouch.WindowCondition` (les routes et la synchro des photos de bon ne voient **jamais** une photo de dépense ; une photo de dépense en attente n'expire pas ; dans `SyncTouch`, les photos de dépense suivent les lignes du titulaire, pas le « toucher » général).

## 5. Contrat d'API (résumé, détail dans `docs/api/caisse-chef-chantier.md`)
Routes **hors** `/sites/{siteId}` : la direction voit des chantiers où elle n'est pas affectée (ADR 0024). `{box}` = `/cash-boxes/{boxId}`.

| Passe | Méthode et route (`/api/v1`) | Permission |
|---|---|---|
| 1A | GET `/cash-boxes/mine` · `/cash-boxes/{boxId}` · `{box}/ledger` · `{box}/expenses/{id}` | `CashBoxes.View` + visibilité |
| 1A | GET `/cash-holders` · `/cash-boxes/filters` | `View` + (`ViewAll` ou `Control`) |
| 1A | GET `/cash-boxes/eligible-holders` · POST `/cash-boxes` · PUT `{box}/threshold` | `CashBoxes.Manage` |
| 1A | POST `{box}/fundings` · `{box}/fundings/{id}/cancel` | `CashBoxes.Manage` |
| 1A | POST `{box}/fundings/{id}/confirm` · `dispute` | `CashBoxes.Use` |
| 1A | POST, PUT `{box}/expenses[/{id}]` · POST `.../cancel` · GET `/cash-expenses/check` | `CashBoxes.Use` |
| 1A | POST, DELETE `{box}/expenses/{id}/photos[/{photoId}]` · PUT `/cash-photos/{id}/content` | `CashBoxes.Use` |
| 1A | GET `/cash-photos/{id}/content` · `/cash-categories` · `/settings/cash` | `CashBoxes.View` |
| 1B | GET `/cash-expenses` · POST `/cash-expenses/approve` · `{box}/expenses/{id}/approve`, `request-info`, `reject`, `undo-review` | `CashExpenses.Control` |
| 1B | POST `{box}/expenses/{id}/resubmit` · `move` · `{box}/returns` | `CashBoxes.Use` |
| 1B | POST `{box}/returns/{id}/confirm`, `dispute` · `{box}/returns/observed` · `{box}/close` | `CashBoxes.Manage` |
| 1B | POST `{box}/returns/{id}/cancel` | `View` ; service : titulaire, ou direction si contestée |
| 1B | GET `/cash-advances` · `/payroll/cash-advances` | `CashBoxes.View` · `Payroll.View` |
| 3 | Comptages `{box}/counts...`, GET `/cash-summary`, `{box}/statement`, POST et PUT `/cash-categories` | voir contrat |

**Permissions** (matrice par défaut)
| Permission | Admin | Direction | ChefChantier | Attribuable |
|---|---|---|---|---|
| `CashBoxes.View` | O | O | O | oui (ajoutée d'office avec `Control`) |
| `CashBoxes.ViewAll`, `CashBoxes.Manage`, `CashCategories.Update` | O | O | | **non** (Direction seulement) |
| `CashBoxes.Use` | | | O | oui, sans effet pour un non-titulaire |
| `CashExpenses.Control` | O | O | | **oui** |

Nouveaux codes : `CAISSE_DEJA_OUVERTE`, `CHEF_NON_AFFECTE`, `CAISSE_OUVERTE_SUR_CHANTIER`, `CAISSE_CLOTUREE`, `TITULAIRE_DESACTIVE`, `JUSTIFICATIF_OU_MOTIF_OBLIGATOIRE`, `AUTO_CONTROLE_INTERDIT`, `MONTANT_SUPERIEUR_AU_DISPONIBLE`, `CLOTURE_IMPOSSIBLE`, `COMPTAGE_EN_COURS` (3), `CATEGORIE_EXISTANTE` (3).

## 6. Synchronisation hors ligne (lot 2, ADR 0026)

### Constats vérifiés dans le code
| Point | Constat | Conséquence |
|---|---|---|
| Push sans chantier | `SyncOperation.SiteId` est facultatif dans le protocole, mais chaque handler l'exige (`RequireSite`) | Aucun changement de protocole : toute opération de caisse envoie le `siteId` **de la caisse** ; le serveur vérifie qu'il correspond |
| Droits au push | Les handlers existants appellent `ISiteAccess` : une Direction non affectée recevrait `INTROUVABLE` | Les handlers et services de caisse passent par `CashAccess`, jamais par `ISiteAccess` (dès la 1A pour les services) |
| Pull de la direction | `SyncPullService` limite aux chantiers affectés ; le téléphone supprime les lignes sans chantier (`deleteOrphans`) | Sources de caisse sans filtre d'affectation pour `CashBoxes.Manage` ; tables de caisse sans clé étrangère vers `sites`, hors du nettoyage des orphelins |
| `Photo` | `DeliveryId` obligatoire ; `PhotoSyncSource` et la lecture REST envoient toute photo du chantier à qui a `DeliveryPhotos.View` ; le mobile échoue si `deliveryId` manque (`SyncDecodeException`) | Entité de synchro **distincte** `cashPhoto` (un ancien APK l'ignore) ; filtres `DeliveryId != null` côté bons (ADR 0025) |
| Expiration des photos | `PhotoMaintenance` supprime après 7 jours une photo dont le fichier n'est pas arrivé | Exclure les photos de dépense (une semaine sans réseau ne doit pas perdre un reçu) |
| `SyncTouch` | Touche toutes les lignes `ISiteScoped` d'un chantier à chaque affectation | Tables de caisse : seulement les lignes du titulaire affecté |
| Fenêtre de synchro | `SyncWindow` ne filtre que demandes, livraisons et leurs photos | **Aucune fenêtre** pour la caisse (volume d'un seul chef, caisses clôturées consultables) ; `SyncWindow.Photos` laisse déjà passer une photo sans livraison |
| Ordre d'envoi | `SyncDependencies` ne lie que demandes, livraisons et zones | Ajouter `cashBoxId`, `targetCashBoxId`, `expenseId`, `expenseClientId`, `newExpenseClientId`, `transferId`, `transferClientId`, `photoId`, `photoClientId` : les opérations d'une caisse restent dans l'ordre (sinon faux « Dépassement ») ; même règle dans `SyncEngine._dependsOn` |
| Solde après envoi | Le push précède le pull : une opération retirée de la file avant le pull fausse le solde affiché | La réponse d'une opération de caisse contient les caisses recalculées (`cashBoxes`) |
| Chiffrement | ADR 0008 : SQLCipher exigé avant de synchroniser des intervenants | Nom et métier seulement, aux seuls titulaires ; **retenu, à revoir après tests** (ADR 0026) |

### Entités
« Titulaire » = `CashBoxes.Use` ; « Direction » = `CashBoxes.Manage`.

| Entité | Reçue par | Hors ligne | Conflit |
|---|---|---|---|
| `cashCategory` (globale) | titulaire | lecture | serveur |
| `sitePerson` | titulaire : personnes affectées à ses chantiers (nom, métiers ; jamais téléphone, adresse, tarif), pierres tombales | lecture | serveur |
| `cashBox` | titulaire : **ses** caisses sur ses chantiers affectés · Direction : les caisses **ouvertes** de tous les chantiers, **sans solde ni total** (pierre tombale à la clôture) | lecture | serveur |
| `cashTransfer` | titulaire : transferts de ses caisses · Direction : **alimentations** des caisses ouvertes | titulaire : créer RET, confirmer, contester, annuler · Direction : **créer une alimentation** | transitions : le serveur gagne ; création idempotente par `clientId` |
| `cashExpense` | titulaire seulement | créer, corriger, annuler, renvoyer, changer de caisse | création idempotente ; correction à trois valeurs, tout ou rien (ADR 0011) ; dépense contrôlée entre-temps : `conflict`, aucune copie |
| `cashPhoto` | titulaire seulement, pierres tombales | ajouter, retirer | ajout seul ; retrait refusé si la dépense est contrôlée |

- **Alimentation saisie par la direction sur le téléphone** : « En attente d'envoi » ; le serveur ne change aucun solde (A-2) et le chef ne la voit qu'après synchronisation, « À confirmer ». Caisse clôturée, titulaire désactivé ou droit retiré entre-temps : `rejected` (`CAISSE_CLOTUREE`, `TITULAIRE_DESACTIVE`, `INTERDIT`), gardée dans « À vérifier ». Ouvrir, annuler, contrôler et clôturer restent sur le web.

- Création refusée (caisse clôturée, droit perdu) : `rejected`, ligne locale et photos gardées dans « À vérifier ». « Mettre sur ma nouvelle caisse de ce chantier » réécrit la saisie en attente (même `clientId`, nouveau `cashBoxId`, photos suivies). Aucun traitement serveur spécial (H-CAI-23).
- Correction ou changement de caisse d'une dépense **jamais envoyée** : le mobile réécrit l'opération `create` en attente et ses photos ; une opération en cours d'envoi donne au contraire une opération `update` ou `move`.
- Solde provisoire (calcul §3) : dernier solde serveur + effet des seules opérations `pending` ou `sending` (jamais `conflict` ni `rejected`).
- Déploiement : le changement de permissions relance un rechargement complet des téléphones ; la migration Drift remet aussi le curseur à zéro.

## 7. Interfaces (français et arabe, montants et numéros de gauche à droite)

### Web : `features/cash`, section de menu « Caisse »
| Route | Écran | Filtres et actions | Passe |
|---|---|---|---|
| `/cash/boxes` | Caisses par chef, total général, ligne dépliable par caisse | chantier, « Inclure les clôturées », tri ; Ouvrir (modale), Alimenter ; rappel « les saisies sans réseau apparaissent à leur arrivée » | 1A |
| `/cash/mine` | Mes caisses (pastilles chantier et solde, total, à confirmer, à compléter et rejetées, journal) ; lisible sur navigateur de téléphone | + Dépense, Avance ouvrier, J'ai reçu, Contester ; Rendre (1B) | 1A |
| `/cash/boxes/:boxId` | Fiche caisse : solde, disponible, marques, journal paginé | catégorie, statut, mois, période, sans reçu ; Alimenter, Annuler une alimentation, Seuil ; Clôturer et « constatée par la direction » (1B) | 1A, 1B |
| `/cash/boxes/:boxId/expenses/:expenseId` | Tiroir : détail, photos, historique | Corriger, Annuler, photos (1A) ; contrôle, Renvoyer, Mettre sur une autre caisse (1B) | 1A, 1B |
| `/cash/to-control` | Dépenses à contrôler, plus anciennes d'abord, marques | chef, chantier, catégorie, période, statut ; Approuver en un geste, sélection jusqu'à 50, Complément, Rejeter | 1B |
| `/cash/advances` | Avances par personne et par mois | mois, chantier, chef, nom ; total, rejetées à part | 1B |
| `/cash/summary`, `/cash/categories` ; comptages sur la fiche ; relevé imprimable | Synthèse, export Excel, impression, catégories | | 3 |

- Saisie web d'une dépense : montant (grand, formaté, « en dinars, pas en centimes »), catégorie, photo JPEG réduite (`photoImage.ts`, à déplacer dans `shared/`) ou motif. Pas de « chantier courant » sur le web : caisse préchoisie si elle est unique ou si l'on part de sa fiche.
- Envoi : dépense (`withPhoto`), puis métadonnées, puis fichier, avec « Réessayer l'envoi » (modèle `useDeliveryPhotoUpload`).
- Écran des rôles : les permissions `reservedToDirection` sont désactivées avec leur explication.

### Mobile : `features/cash` (lot 2 ; comptage au lot 3)
| Écran | Contenu et actions | Hors ligne |
|---|---|---|
| Accueil | Entrée « Mes caisses » en un geste (avec `CashBoxes.Use`) | oui |
| Mes caisses | Pastilles « UV18 · 192 499,50 », chantier en grand, solde en très grand, « Provisoire », « Données du JJ/MM/AAAA HH:MM », alimentations à confirmer en tête, « + DÉPENSE », « AVANCE OUVRIER », « Rendre » secondaire, journal (20 puis au défilement, filtres mois et statut) | oui |
| Nouvelle dépense | En-tête chantier, code, solde ; montant (clavier ouvert) → catégorie → « Photo du reçu » (prise puis validation = enregistrement) ou « Sans reçu » (motif = enregistrement). Date, personne (8 récents, recherche), bénéficiaire, remarque : facultatifs. 6 gestes avec photo, 5 sans | oui |
| Détail | Corriger, annuler, mettre sur une autre caisse, compléter et renvoyer, photos | oui |
| Réception | « J'ai reçu » (montant et chantier en grand, 2 gestes), « Contester » | oui |
| À vérifier | Motif, chantier, montant, photos ; version serveur ; nouvelle caisse ou abandon confirmé | oui |
| **Direction** : Caisses (accueil, avec `CashBoxes.Manage`) | Caisses ouvertes de tous les chantiers (chef, code et nom du chantier, numéro), les 5 dernières alimentées en tête, recherche par chef ou chantier, « Données du JJ/MM/AAAA HH:MM ». **Aucun solde, aucune dépense** | oui |
| **Direction** : Alimenter | Choisir la caisse (aucune préchoisie), montant (« en dinars, pas en centimes »), « Enregistrer », confirmation avec chef et chantier en grand ; date, mode (Espèces), référence et remarque facultatifs ; « Même montant déjà remis aujourd'hui » non bloquant | oui |
| **Direction** : Remises | « En attente d'envoi : pas encore visible par le chef » (corriger, abandonner), puis « Envoyée : à confirmer par le chef », « Confirmée », « Contestée » (motif, montant reçu), « Annulée » ; refus dans « À vérifier » | oui |
| Comptage (lot 3) | « Comptez seulement l'argent de la caisse [chantier] » ; montant, écart, explication | réseau obligatoire |

Brouillon de la dépense **enregistré avant d'ouvrir l'appareil photo** et photo récupérée au redémarrage (`retrieveLostData`) : un téléphone d'entrée de gamme peut tuer l'application pendant la prise.

## 8. Découpage des tâches
Chaque passe se livre et se vérifie seule. **Seule la 1A est lancée** ; 1B, 2 et 3 attendent les tests de l'utilisateur et peuvent changer. **Aucune mise en production avant la fin de 1B** (en 1A rien ne peut être clôturé, donc un chef avec caisse ne peut plus être retiré d'un chantier ; verrou A-14). **Aucun argent réel saisi par les chefs avant la fin du lot 2.** Critères notés `001.1` pour `CA-CAI-001.1`.

**Ce que l'utilisateur pourra tester après la 1A** (web, développement ou préproduction) : ouvrir, alimenter, confirmer, contester, dépenser avec photo, corriger, annuler, voir les caisses. Pas encore : approuver, rejeter, rendre, clôturer, mettre sur une autre caisse, liste des avances, mobile.

### Passe 1A, à développer maintenant : ouvrir, alimenter, dépenser, voir (11 tâches)
**Avancement (2026-12-01) :** 1A.1 à 1A.4 faites par backend-dotnet (build et tests verts, `openapi.json` exporté ; écarts au contrat : `docs/api/caisse-chef-chantier.md`, section 8). **Décision de l'utilisateur : plus d'étape QA** (1A.5, 1A.10) : il teste lui-même ; 1A.6 à 1A.8 faites par frontend-react (2026-12-02 : `features/cash`, API régénérée, FR et AR ; `npm run verify` vert) ; 1A.9 et 1A.11 restent à faire.
| # | Agent | Tâche (modules, fichiers, endpoints) | Dépend de | Critères couverts |
|---|---|---|---|---|
| 1A.1 | backend-dotnet | Fondations : `PermissionResources`, `Permissions`, `RolePermissionMatrix`, ensemble « réservées à Direction » dans `RoleAdminService` (+ `reservedToDirection`, ajout d'office de `View` avec `Control`) ; codes de la passe dans `ErrorCodes`, `ErrorCatalog`, `docs/api/codes-erreur.md` ; `NumberPrefixes` ; compte de démonstration `chef2.dev`. Base : lancer les tests existants et noter le résultat | | 001.5, 008.6 |
| 1A.2 | backend-dotnet | Domaine `Chantier.Core/Cash` (règles, calcul des totaux, journal, doublon, `CashOptions` section `Cash`) ; entités, configurations, migration `AddCashBoxes`, seeder des catégories ; `SyncTouch` filtré par titulaire ; tests unitaires §1, §2, §6 | 1A.1 | 003.4, 003.5, 003.6, 007.9, calculs |
| 1A.3 | backend-dotnet | Services et contrôleurs `Cash` selon **A-12** : ouverture (`Cash:AllowOpening`, A-14), titulaires éligibles, alimentation et sa confirmation, contestation, annulation, seuil, mes caisses, détail, journal, vue par chef, filtres ; services d'alimentation prêts pour le push (contexte API ou synchro, `clientId`, `clientCreatedAt`, accès par `CashAccess` seulement) ; titulaire désactivé : `TITULAIRE_DESACTIVE` ; marque `PossibleDuplicate` sur les alimentations ; on n'alimente jamais sa propre caisse ; refus dans `SiteMemberService`, `SiteService`, `UserAdminService` ; tests `CashAtomicityTests` et `CashConcurrencyTests` (caisses et transferts) | 1A.2 | 001.1 à 001.4, 001.7, 001.8, 002.1 à 002.4, 002.7 à 002.9, 007.1, 007.5, 007.7, 007.8, 008.1 à 008.5, 008.8 à 008.10, 013.5, 015.7 (refus serveur), 015.8, 015.10 |
| 1A.4 | backend-dotnet | Dépenses (créer, corriger, annuler) selon **A-12**, tests d'atomicité et de simultanéité des dépenses, `check`, catégories (lecture), `settings/cash` ; photos de dépense (service, routes, 5 au plus, retrait) ; protection des photos de bon, de leur synchro et de la maintenance ; export `docs/api/openapi.json` | 1A.3 | 003.1, 003.8 à 003.11, 003.15, 004.1, 004.2, 004.4 à 004.7, 005.2, 005.3, 005.6, 005.7, 005.10, 006.1, 006.3, 006.4, 006.7 à 006.9 |
| 1A.5 | qa-tests | **Point de contrôle serveur, avant le web** : build et tous les tests verts, tests A-12, accès aux caisses et aux photos, migration sur base avec photos de bon, OpenAPI exporté ; résultats consignés | 1A.4 | 003.11, 004.7, A-12 |
| 1A.6 | frontend-react | `npm run generate:api` ; `features/cash` (types, zod, textes `cash.json` et `errors.json` FR et AR), ressources de permission, routes, menu, étiquettes de cache, écran des rôles | 1A.5 | 007.8, 008.6 |
| 1A.7 | frontend-react | Direction : `/cash/boxes`, ouverture (bouton masqué si `openingEnabled` est faux), fiche caisse, journal, alimenter et annuler (avertissement « Même montant déjà remis aujourd'hui », marque « Doublon possible », refus pour un titulaire désactivé), seuil | 1A.6 | 001.1 à 001.3, 001.5 à 001.7, 002.1, 002.7, 008.1 à 008.5, 008.8 à 008.10 |
| 1A.8 | frontend-react | Chef : `/cash/mine`, confirmer (« Remis par [nom] le JJ/MM/AAAA ») et contester, nouvelle dépense et avance ouvrier avec photo et « Réessayer l'envoi », lien « Ajouter une personne au chantier », détail, correction (dont « Journalier occasionnel » vers « Avance ouvrier »), annulation, ajout et retrait de photo | 1A.6 | 002.2, 002.3, 002.5, 003.1 à 003.6, 003.9, 003.13 à 003.15, 004.1, 004.4, 004.5, 005.1 à 005.3, 005.10, 006.1, 006.3, 007.1, 007.2, 007.9 |
| 1A.9 | devops-ci | (1) **Défaut existant** : la règle de `chantier-frontend/nginx.conf` (`^/api/v1/photos/...`) ne correspond pas à `/api/v1/sites/{siteId}/photos/{id}/content` (limite 1 Mo appliquée) : corriger pour les photos de bon **et** `/api/v1/cash-photos/{id}/content` ; même règle et `img-src blob:` dans `docs/exploitation/proxy-et-production.md` ; script `scripts/ci/check-proxy-limits.ps1`. (2) `Cash__AllowOpening=true` dans `docker-compose.preprod.yml`, variable documentée pour la production (absente = fermé). (3) `azure-pipelines.yml` : déclencheurs `main` au lieu de `master` ; mettre à jour `docs/exploitation/ci.md` | 1A.4 | 004.1 |
| 1A.10 | qa-tests | Droits (tableau complet, 404 sur la caisse d'autrui), concurrence, cas négatifs, non-régression des photos de livraison (REST, synchro, maintenance), volumes 008.8, parades 1A du §10 | 1A.7, 1A.8, 1A.9 | tous ceux de la passe |
| 1A.11 | revue-securite-perf | Accès aux objets, fuite de photos, affectation de masse, journaux, transactions, performance de la vue par chef et du journal | 1A.7, 1A.8 | A-10, A-11, A-12 |

### Passe 1B : contrôler, rendre, clôturer (7 tâches)
| # | Agent | Tâche | Dépend de | Critères couverts |
|---|---|---|---|---|
| 1B.1 | backend-dotnet | File à contrôler et marques ; approuver, complément, rejeter, annuler un contrôle, lot de 50 ; renvoyer ; mettre sur une autre caisse ; export OpenAPI | 1A | 009.1 à 009.9, 009.11, 004.3, 005.10, 006.2, 006.4, 006.7 |
| 1B.2 | backend-dotnet | Restitutions (et « constatée par la direction »), annulation par la direction si contestée, clôture, liste des avances (deux routes) | 1B.1 | 010.1 à 010.3, 010.5, 010.7, 013.1 à 013.4, 013.6, 005.4, 005.8, 005.9, 006.9 |
| 1B.3 | frontend-react | `/cash/to-control`, actions de contrôle dans le tiroir, confirmation « photo pas encore arrivée », Renvoyer, Mettre sur une autre caisse | 1B.1 | 009.1 à 009.11, 004.3, 006.2, 006.4 |
| 1B.4 | frontend-react | Rendre de l'argent (« Tout rendre »), confirmation et contestation, actions constatées, clôture et liste des blocages, messages de refus sur affectation, rôle et archivage, `/cash/advances` | 1B.2 | 010.1 à 010.3, 010.7, 013.1 à 013.5, 005.4, 005.9 |
| 1B.5 | qa-tests | Cycle complet §1, §2 bis, §4 bis (variante 1 et blocage de la variante 2), §5, §6 ; scénario e2e `cash.spec.ts` | 1B.3, 1B.4 | tous ceux du lot 1 |
| 1B.6 | revue-securite-perf | Auto-contrôle, contrôleur délégué, 500 dépenses à contrôler, courses entre contrôle et correction | 1B.3, 1B.4 | 009.9, 009.11 |
| 1B.7 | expert-metier-chantier | Validation métier du lot 1 | 1B.5, 1B.6 | stories 001 à 010, 013 |

### Passe 2 : le mobile, hors ligne (11 tâches)
L'alimentation par la direction sur mobile est la story US-CAI-015 (D-CAI-05, H-CAI-26 à H-CAI-30).

**Avancement (2026-12-02) :** 2.1 et 2.2 faites (sans agent, décision de l'utilisateur, QA non lancée) : sources de synchro
`cashCategory`, `sitePerson`, `cashBox` (forme réduite pour la direction, pierre tombale à la clôture), `cashTransfer`
(alimentations seules pour la direction), `cashExpense` (sans `PossibleDuplicate`), `cashPhoto` ; `ParentRank`, `SyncDependencies` ;
handlers de push `cashExpense` (create, update à trois valeurs ADR 0011, transitions cancel/resubmit/move), `cashTransfer`
(create Funding/Return, transitions confirm/dispute/cancel), `cashPhoto` (create, remove) ; `TierSyncTouch` (un renommage ou un
changement de métier touche les affectations du tiers). 10 nouveaux tests d'intégration (`CashSyncTests`), build et suite complète
vérifiés. Écart non prévu dans le contrat initial : la réponse de `move` porte aussi `previousExpense` (l'originale, annulée) en
plus de `expense` (la nouvelle), conformément à la forme `{ expense?, previousExpense?, ... }` déjà annoncée au §7.
| # | Agent | Tâche | Dépend de | Critères couverts |
|---|---|---|---|---|
| 2.1 | backend-dotnet | Pull : `SyncEntities`, sources `cashCategory`, `sitePerson`, `cashBox`, `cashTransfer`, `cashExpense`, `cashPhoto` (portée titulaire et direction), `ParentRank`, toucher les `SiteTier` quand un tiers change, test d'architecture des sources | 1B | 007.4, 007.6, 011.9, 005.6, 005.8, 015.12, 015.13 |
| 2.2 | backend-dotnet | Push : handlers `cashExpense`, `cashTransfer` (dont l'alimentation par la direction), `cashPhoto` (journal d'opérations, aucune règle dans les handlers, `CashAccess`), `SyncDependencies`, export OpenAPI | 2.1 | 002.6, 003.7, 003.8, 004.2, 004.6, 006.5, 006.7, 010.4, 011.1 à 011.5, 011.7, 015.3, 015.4, 015.7, 015.8, 015.10 |
| 2.3 | mobile-flutter | Client régénéré ; Drift schéma **5** : `cash_categories`, `site_people`, `cash_boxes`, `cash_transfers`, `cash_expenses` (sans clé étrangère vers `sites`, hors orphelins), `delivery_photos` et `pending_photo_files` (`deliveryId` nullable, `expenseId`) par migration sans perte, curseur remis à zéro ; décodeurs, purge, `deleteSiteCascade` (lignes de caisse supprimées seulement sans `CashBoxes.Manage`), rechargement sur changement de permissions ; tests de migration avec photos en attente et `cash_privacy_test.dart` | 2.1 | 007.4, 007.6, 011.6 |
| 2.4 | mobile-flutter | Domaine pur : saisie des dinars (virgule et point), dates, solde provisoire, journal, doublon ; tests §3 et §1 | 2.3 | 003.3, 003.5, 003.6, 007.2, 007.3 |
| 2.5 | mobile-flutter | Entrée d'accueil, « Mes caisses », journal, réception et contestation hors ligne, choix de la caisse | 2.2, 2.4 | 002.2, 002.3, 002.6, 007.1 à 007.3, 007.5, 007.7 à 007.9 |
| 2.6 | mobile-flutter | Nouvelle dépense et avance ouvrier, photos (généraliser `PhotoUploadService` et `PhotoFiles`), brouillon avant la prise | 2.5 | 002.5, 003.1 à 003.10, 003.12 à 003.15, 004.1, 004.2, 004.5 à 004.7, 004.9, 005.1 à 005.3, 005.6 |
| 2.7 | mobile-flutter | Détail, correction, annulation, renvoi, autre caisse, restitution ; `SyncEngine` (ordre par caisse), « Envois en attente » et « À vérifier » (nouvelle caisse du chantier, abandon avec les photos) | 2.6 | 006.1 à 006.7, 009.3, 010.1 à 010.4, 011.1 à 011.8 |
| 2.8 | mobile-flutter | Direction : entrée « Caisses », caisses ouvertes sans solde, « Alimenter » hors ligne (5 gestes, aucune caisse préchoisie, `clientId`, confirmation, doublon du jour), remises (corriger ou abandonner avant envoi, suivi), refus dans « À vérifier » (« Ressaisir sur une autre caisse », « Abandonner » ; chef et chantier gardés dans la saisie) ; accueil utilisable sans chantier affecté | 2.5 | 015.1 à 015.14 |
| 2.9 | qa-tests | Une semaine hors ligne (40 dépenses, 25 photos, 2 caisses), coupures, 200 saisies en file, téléphone partagé, ancien APK contre nouveau serveur, alimentation de la direction jusqu'à la confirmation du chef, arabe et grande police | 2.7, 2.8 | stories 002, 007, 011, 015 |
| 2.10 | revue-securite-perf | Données du téléphone (chef et direction), séparation des comptes, aucun montant dans les journaux, listes de 1 000 opérations | 2.7, 2.8 | 007.4, 007.7, A-11 |
| 2.11 | expert-metier-chantier | Validation terrain avec un chef et la direction ; relecture de l'arabe | 2.9, 2.10 | lot 2 |

### Passe 3 : arrêter les comptes (7 tâches)
| # | Agent | Tâche | Dépend de | Critères couverts |
|---|---|---|---|---|
| 3.1 | backend-dotnet | Comptages (migration `AddCashCounts`, calcul §4, marque « Antérieure au comptage » sur dépense et alimentation, « Vérifiez les enveloppes », rappel de remise non envoyée avant « Passer en gain »), blocage de clôture, comptage à la place du chef | 2 | 012.1 à 012.14, 013.4, 008.1 |
| 3.2 | backend-dotnet | Synthèse, relevé Excel par caisse (`XlsxWorkbook`), gestion des catégories, export OpenAPI | 2 | 014.1 à 014.5 |
| 3.3 | frontend-react | Comptages, synthèse, export, impression FR ou AR, catégories, total des avances à côté de la retenue sur la fiche de paie | 3.1, 3.2 | 012.3 à 012.6, 012.12, 012.13, 014.1 à 014.6, 005.5 |
| 3.4 | mobile-flutter | Comptage en ligne (aperçu, explication, annulation), dernier écart sur la caisse, marque sur la dépense | 3.1 | 012.1, 012.2, 012.7 à 012.10 |
| 3.5 | qa-tests | Cas §4 A à I, §4 bis variante 2, export 5 000 lignes | 3.3, 3.4 | stories 012, 014 |
| 3.6 | revue-securite-perf | Droits sur export et synthèse, données de paie | 3.3, 3.4 | 012.11, 014.4 |
| 3.7 | expert-metier-chantier | Validation avant la première fin de mois | 3.5, 3.6 | lot 3 |

## 9. Stratégie de test
- **Unitaires** (sans base) : totaux et disponible, journal, dépassement, transitions et motifs, montants (0, négatif, 3 décimales), dates en heure d'Algérie (02/12 à 00 h 30), doublon.
- **`CashAtomicityTests`** (SQL Server, base dédiée) : une contrainte `CHECK` temporaire (`WITH NOCHECK`) sur `CashBoxes` puis sur `CashEvents` fait échouer une écriture **après** les précédentes ; on vérifie qu'il ne reste ni ligne, ni historique, ni changement de totaux, et que le numéro suivant réutilise le même. Cas : ouverture (caisse et alimentation), alimentation, confirmation, dépense, correction, annulation ; en 1B déplacement (les deux caisses), contrôle, restitution, clôture.
- **`CashConcurrencyTests`** : deux dépenses de 3 000,00 simultanées sur 5 000,00 (solde −1 000,00, une seule marque, deux numéros distincts) ; 20 dépenses en parallèle (solde exact, aucun numéro en double) ; confirmation d'alimentation et dépense en même temps ; deux ouvertures ; ouverture contre retrait d'affectation ; même `clientId` en parallèle (une ligne).
- **Autres intégrations** : approbation avec version périmée, 404 pour la caisse et la photo d'autrui, journaux sans donnée.
- **Non-régression** : `PhotoTests`, `PhotoMaintenanceTests`, `DeliverySyncTests`, `SyncWindowTests`, tests d'architecture (`SyncArchitectureTests` ; `ControllerArchitectureTests` : exception déclarée pour `SiteId` dans la demande d'ouverture).
- **Web** : formulaires, gestes, états sans droit, RTL, petit écran. **Mobile** : widgets, migration Drift 4 → 5, scénarios hors ligne, gestes comptés.

## 10. Risques : chacun a une tâche et un test
| N° | Risque (impact) | Parade et tâche | Test qui le prouve | Passe |
|---|---|---|---|---|
| RQ-01 | Solde faux par écritures simultanées (Bloquant) | Verrou par caisse, recalcul complet : 1A.2 à 1A.4 | `CashConcurrencyTests` (1A.3, 1A.4, rejoués en 1A.5) | 1A |
| RQ-02 | Écriture partielle : ligne sans solde, sans historique ou numéro perdu (Bloquant) | A-12 : 1A.3, 1A.4 ; mêmes règles en 1B.1 et 1B.2 | `CashAtomicityTests` | 1A, 1B |
| RQ-03 | Photo de dépense visible par les routes ou la synchro des bons (Bloquant) | Filtres et routes séparées : 1A.4 | `CashPhotoAccessTests` ; un porteur de `DeliveryPhotos.View` obtient 404 et aucune ligne `photo` au pull ; `PhotoTests` et `DeliverySyncTests` verts (1A.5) | 1A |
| RQ-04 | Migration de `Photos` qui abîme les photos de bon (Bloquant) | `AddCashBoxes` additive : 1A.2 | Test de migration sur base contenant des photos de bon (modèle `RequestGroupMigrationTests`) | 1A |
| RQ-05 | Reçu expiré par la maintenance (Fort) | Photos de dépense exclues : 1A.4 | `PhotoMaintenanceTests` : photo de dépense en attente depuis 8 jours gardée | 1A |
| RQ-06 | Envoi web interrompu : reçu manquant ou en double (Moyen) | « Réessayer l'envoi » avec le même `clientId` : 1A.8 | Test du composant : panne au `PUT`, nouvel essai, une seule photo | 1A |
| RQ-07 | Envoi de photo refusé derrière nginx, limite 1 Mo (Fort, **constaté à la lecture**) | 1A.9 (1) | `check-proxy-limits.ps1` en préproduction : 3 Mo acceptés sur les deux routes, 413 sur une autre route | 1A |
| RQ-08 | Caisses créées en production alors qu'on ne peut pas encore les clôturer (Fort) | A-14 : 1A.3 et 1A.9 (2) | Intégration : réglage absent ou faux, 403 et rien n'est créé | 1A |
| RQ-09 | CI jamais déclenchée (`master` au lieu de `main`) (Moyen, constaté) | 1A.9 (3) | Exécution du pipeline observée sur la demande de fusion ; sans liaison Azure DevOps, le signaler et consigner les résultats locaux (1A.10) | 1A |
| RQ-10 | Ancien APK bloqué par une ligne inconnue (Fort) | Entité `photo` inchangée (1A.4), nouveaux noms d'entités (2.1) | 1A : pull d'un chef après une dépense avec photo, aucune ligne nouvelle sous `photo` ; 2.9 : ancien APK contre nouveau serveur | 1A, 2 |
| RQ-11 | Passe trop grosse, défauts découverts tard (Moyen) | Point de contrôle serveur 1A.5 avant le web ; 1A seule | Rapport 1A.5 : build et tests verts avant 1A.6 | 1A |
| RQ-12 | Personne absente de la liste : avance non rattachée (Moyen) | « Journalier occasionnel » puis correction sur le web (005.2, 005.10) : 1A.8 ; raccourci mobile : 2.6 ; « Demander un complément » : 1B.1 | 1A : la dépense n'entre dans les avances qu'une fois corrigée ; 2.9 : saisie hors ligne puis correction web. Reste : une correction oubliée n'entre pas dans les avances | 1A, 2 |
| RQ-13 | Reçu perdu sur téléphone (application tuée pendant la prise, migration Drift) (Fort) | Brouillon avant la prise : 2.6 ; migration : 2.3 | Widget : redémarrage et `retrieveLostData` ; migration 4 vers 5 avec file pleine | 2 |
| RQ-14 | Téléphone volé : base non chiffrée (chef : noms et ses montants ; direction : noms des chefs et montants remis) (Moyen) | Données minimales, purge, session hors ligne limitée : 2.3, 2.10 | `cash_privacy_test.dart` : ni téléphone ni tarif ; direction sans solde, dépense, bénéficiaire ni personne ; purge à la déconnexion et sur `ACCES_RETIRE`. **Reste un risque accepté tant que la base n'est pas chiffrée** | 2 |
| RQ-15 | Alimentation de la direction refusée ou effacée du téléphone (chantier non affecté) (Fort) | `CashAccess` : 1A.3 ; push et pull : 2.1, 2.2 ; téléphone : 2.3 | 1A : une Direction non affectée alimente par REST ; 2 : même chose par push, les lignes survivent au nettoyage des orphelins | 1A, 2 |
| RQ-16 | Même remise saisie deux fois (web et mobile) (Moyen) | Avertissement : 1A.7, 2.8 ; le chef confirme ou conteste | Même `clientId` : une ligne (1A) ; deux saisies distinctes : avertissement et contestation (2.9) | 1A, 2 |
| RQ-17 | Alimentation hors ligne refusée (caisse clôturée, titulaire désactivé, droit retiré) : argent remis non tracé (Moyen) | `rejected` gardé dans « À vérifier » : refus serveur 1A.3, push 2.2, écran 2.8 | 1A : alimenter un titulaire désactivé, `TITULAIRE_DESACTIVE` ; 2 : push refusé pour chaque code, saisie conservée | 1A, 2 |

## 11. Hypothèses et recommandations d'architecture
**Retenues par l'utilisateur le 01/12/2026, à revoir après ses tests** (il valide ou change).

| N° | Recommandation retenue | Alternative |
|---|---|---|
| H-ARCH-CAI-01 | Noms et métiers des personnes du chantier synchronisés sans SQLCipher, vers les seuls titulaires (ADR 0026) | Chiffrer la base avant le lot 2 (lot supplémentaire, migration des saisies en attente) |
| H-ARCH-CAI-02 | Pas d'ajout d'une personne depuis le mobile. Personne absente hors ligne : « Journalier occasionnel » avec son nom, puis correction vers « Avance ouvrier » une fois la personne ajoutée sur le web | Écran mobile d'ajout hors ligne (environ 2 tâches de plus) |
| H-ARCH-CAI-03 | « À contrôler » en **total** = Saisie + À compléter (pour que dépensé = approuvé + à contrôler) ; la **file** de contrôle montre les Saisies par défaut | |
| H-ARCH-CAI-04 | Gestion des catégories (écran) au lot 3 ; les dix catégories sont livrées en 1A | L'avancer en 1B |
| H-ARCH-CAI-05 | Droits « tout voir », « gérer » et « catégories » non attribuables à un autre rôle ; seul le contrôle l'est | Les rendre attribuables comme la paie |
| H-ARCH-CAI-06 | Personne payée acceptée si elle était affectée au chantier à la date de la dépense (retrait postérieur toléré) | Exiger l'affectation à l'arrivée |
| H-ARCH-CAI-07 | Web : photos JPEG seulement (ADR 0013) | |
| H-ARCH-CAI-08 | Seuil « gros montant » et 7 jours : configuration serveur (`Cash:*`), sans écran ; seuil « solde bas » réglé par caisse sur le web | |
| H-ARCH-CAI-09 | **La Direction écrit** sur la caisse (exception à « lecture seule ») | Réserver les écritures à l'Admin |
| H-ARCH-CAI-10 | Sur mobile, la direction **alimente seulement** : ouvrir, annuler, contrôler et clôturer restent sur le web | Ajouter l'annulation ou l'ouverture au mobile |
| H-ARCH-CAI-11 | Téléphone de la direction : caisses ouvertes (chef, chantier, numéro) et leurs alimentations ; **aucun solde** (H-CAI-27), dépense, photo, bénéficiaire ni liste de personnes | Ajouter le solde (Q-CAI-14) : quelques champs de plus |
| H-ARCH-CAI-12 | Ouverture fermée par défaut hors développement (`Cash:AllowOpening`, A-14) | S'en remettre à la seule consigne de ne pas déployer |

À faire avec l'accord de l'utilisateur, après ses tests : mettre à jour `CLAUDE.md` et le skill `metier-chantier` (la Direction écrit sur la caisse ; numéros `CAI`, `ALM`, `DEC`, `RET`, `ARR`).

Hors périmètre : celui de la story.

## 12. Décisions
- [ADR 0023](../adr/0023-caisse-par-chef-et-chantier-soldes-et-ecritures.md) : modèle, soldes, verrous, écritures.
- [ADR 0024](../adr/0024-droits-et-visibilite-de-la-caisse.md) : droits, visibilité, routes hors chantier.
- [ADR 0025](../adr/0025-justificatifs-de-depense-photo-generalisee.md) : photos de justificatif.
- [ADR 0026](../adr/0026-caisse-hors-ligne-et-donnees-sur-le-telephone.md) : synchronisation et données sur le téléphone.

## 13. Fini quand (pour chaque passe)
- [ ] Les critères d'acceptation de la passe sont couverts par des tests qui passent
- [ ] Chaque risque du §10 rattaché à la passe a son test, exécuté et réussi
- [ ] Build, tests et lint sans nouvel avertissement ; migrations essayées sur une base existante
- [ ] `docs/api/openapi.json`, `codes-erreur.md` et traductions FR et AR à jour
- [ ] QA et revue sans défaut Bloquant ni Majeur
- [ ] Validation métier « conforme » (fins de 1B, 2 et 3)
