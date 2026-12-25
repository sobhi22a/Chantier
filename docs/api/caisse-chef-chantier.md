# Contrat d'API : caisse par chef de chantier (v1)

**Auteur :** architecte-chantier · **Date :** 2026-12-01 · **Statut :** passe 1A **implémentée côté serveur** (2026-12-01) : le fichier généré [`openapi.json`](openapi.json) fait foi pour les routes 1A et ce document en est la lecture guidée ; les écarts décidés par le backend sont en fin de document. Passes 1B, 2 et 3 : non commencées, sujettes à changement après les tests de l'utilisateur.
**Sources :** `docs/metier/caisse-chef-chantier.md`, `docs/plans/caisse-chef-chantier.md`, ADR 0002, 0009, 0011, 0013, 0023 à 0026.
Conventions inchangées : préfixe `/api/v1`, `camelCase`, énumérations en chaînes, dates `2026-12-01`, horodatages UTC, `version` = chaîne, Problem Details, `clientId` idempotent (201 puis 200 avec la même ressource), `operationId` = `Contrôleur_Action`, listes back-office `?page&pageSize` (50 par défaut, 200 au maximum).
Passes : **1A**, **1B**, **2** (synchronisation), **3**.

> Les codes de la passe 1A sont dans [`codes-erreur.md`](codes-erreur.md) (`ErrorCatalogTests` exige que ce fichier et `ErrorCodes` concordent). Ceux des passes suivantes (`AUTO_CONTROLE_INTERDIT`, `MONTANT_SUPERIEUR_AU_DISPONIBLE`, `CLOTURE_IMPOSSIBLE`, `COMPTAGE_EN_COURS`, `CATEGORIE_EXISTANTE`) y entreront avec leur passe.

## 1. Types
| Type | Valeurs ou règle |
|---|---|
| Montant | nombre JSON, DZD, **2 décimales au plus** (3 décimales : 400, jamais d'arrondi), > 0 sauf `countedAmount` (≥ 0) et seuil (≥ 0) ; les soldes peuvent être négatifs |
| `CashBoxStatus` | `Open` `Closed` |
| `CashTransferKind` | `Funding` `Return` |
| `CashTransferStatus` | `AwaitingConfirmation` `Confirmed` `Disputed` `Cancelled` |
| `PaymentMode` | `Cash` `Cheque` `BankTransfer` |
| `CashExpenseStatus` | `Submitted` `NeedsInfo` `Approved` `Rejected` `Cancelled` |
| `CashTransferMark` | `PossibleDuplicate` (alimentation : autre alimentation non annulée de la même caisse, même montant, même date ; calculée à la lecture, **absente** de la synchro, le téléphone la déduit) `BeforeCount` (3) |
| `CashCountStatus`, `CountTreatment` (3) | `Declared` `Validated` `Refused` `Cancelled` ; `Adjust` `HolderLiable` |
| `CashBoxMark` | `LowBalance` (seuil défini et `balance` < seuil, strictement) `Negative` `Overdraft` (une dépense comptée porte la marque) `PendingConfirmation` (alimentation ou restitution à confirmer) `HolderDisabled` |
| `CashExpenseMark` | `Overdraft` `LargeAmount` (≥ seuil configuré ; jamais sans seuil) `NoProof` (motif et aucune photo reçue) `PhotoPending` (photo en attente, ou ni photo reçue ni motif) `PossibleDuplicate` `Old` (date antérieure de plus de `oldExpenseDays` au jour de saisie, `clientCreatedAt` sinon arrivée, ou antérieure à l'ouverture) `BeforeCount` (3) |

**Listes de motifs** (chaînes ouvertes, dans `GET /settings/cash` ; `Other` impose une remarque)
| Liste | Codes |
|---|---|
| `noProof` | `VendorWithoutReceipt` `PrivateTransporter` `ReceiptLost` `PaidInHand` `Other` (remarque = `note` de la dépense) |
| `expenseCancellation` | `EntryError` `Duplicate` `GoodsReturned` `WrongBox` `Other` |
| `expenseRejection` | `Unjustified` `NotAllowed` `WrongAmount` `Duplicate` `Other` |
| `fundingDispute` | `WrongAmount` (exige `receivedAmount`) `NothingReceived` `WrongBox` `Other` |

Les autres motifs sont un texte libre obligatoire `reasonNote` (≤ 200) : annuler une alimentation ou une restitution, contester une restitution, demander un complément, annuler un contrôle, actions « constatées par la direction », refuser ou annuler un comptage, valider un écart.

## 2. Permissions et visibilité
| Permission | Admin | Direction | ChefChantier | Autres | Attribuable |
|---|---|---|---|---|---|
| `CashBoxes.View` | O | O | O | | oui ; ajoutée d'office avec `CashExpenses.Control` |
| `CashBoxes.ViewAll` | O | O | | | Direction seulement |
| `CashBoxes.Manage` | O | O | | | Direction seulement |
| `CashBoxes.Use` | | | O | | oui |
| `CashExpenses.Control` | O | O | | | oui |
| `CashCategories.Update` | O | O | O | | oui (le chef gère les catégories depuis « Nouvelle dépense », décision du 2026-12-25) |

`GET /roles/permissions` : champ **additif** `reservedToDirection` (booléen). `POST` et `PUT /roles` refusent (400 `VALIDATION`, `errors.permissions`) une permission « Direction seulement » pour un autre rôle.

**Visibilité d'une caisse** (et de ses lignes, photos comprises) : `ViewAll` ; ou titulaire = moi **et** chantier affecté ; ou `CashExpenses.Control` **et** chantier affecté. Sinon **404 `INTROUVABLE`**, identique à une caisse inexistante.
**Actions du titulaire** : `CashBoxes.Use` + titulaire (caisse visible mais pas la sienne : 404). **Contrôle** : `Control` + visibilité + titulaire ≠ moi (sinon 422 `AUTO_CONTROLE_INTERDIT`). Rôle sans la permission : 403 `INTERDIT`.
Toute ligne est vérifiée dans la caisse de la route (sinon 404). Caisse clôturée : toute écriture donne 422 `CAISSE_CLOTUREE`, sauf l'envoi du **fichier** d'une photo déjà déclarée.
La visibilité et les droits de caisse se vérifient par `CashAccess`, **jamais** par l'affectation générique (`[SiteScoped]`, `ISiteAccess`) : une Direction non affectée alimente par REST (1A) comme par le push (2).

**Règles communes à toute écriture (dès la 1A)**
- **Tout ou rien** (plan A-12) : ligne, numéro, historique et totaux dans une seule transaction, sous verrou de la caisse. Une réponse d'erreur signifie que rien n'est enregistré.
- **Renvoi** d'un `clientId` déjà reçu : 200 avec la ressource existante, **avant** tout contrôle d'état (même si la caisse a été clôturée depuis). Même `clientId` sur une autre caisse : 400 `errors.clientId`.
- `clientCreatedAt` (facultatif) : « saisi le » de l'appareil, conservé, jamais utilisé pour décider. La `date` fournie est acceptée dans le passé.

## 3. Réponses
```json
// CashBoxResponse
{ "id": "0192…", "clientId": "7c1e…", "number": "CAI-001",
  "siteId": "0192…", "siteCode": "CH-ECO-UV18", "siteName": "École UV18", "siteNameAr": null,
  "holderUserId": "0192…", "holderName": "Karim Z.", "status": "Open", "openedOn": "2026-11-23",
  "closedAt": null, "closedByName": null, "lowBalanceThreshold": null,
  "balance": 192499.50, "available": 192499.50, "pendingFundingAmount": 0.00, "pendingReturnAmount": 0.00,
  "receivedAmount": 250000.00, "returnedAmount": 0.00, "spentAmount": 57500.50,
  "toControlCount": 1, "toControlAmount": 12500.50, "rejectedAmount": 8000.00,
  "lastHolderOperationAt": "2026-11-29T17:20:00Z", "marks": [], "lastCount": null,
  "version": "52010", "createdAt": "2026-11-23T07:00:00Z", "createdByName": "…" }

// CashTransferResponse
{ "id": "…", "clientId": "…", "clientCreatedAt": null, "cashBoxId": "…", "siteId": "…", "siteCode": "CH-ECO-UV18",
  "kind": "Funding", "number": "ALM-002", "amount": 50000.00, "date": "2026-11-29",
  "paymentMode": "Cash", "reference": null, "note": null, "status": "Confirmed", "observedByDirection": false,
  "dispute": null, "confirmedAt": "…", "confirmedByName": "…", "cancellation": null, "marks": [],
  "version": "…", "createdAt": "…", "createdByName": "…" }

// CashExpenseResponse
{ "id": "…", "clientId": "…", "clientCreatedAt": "…", "cashBoxId": "…", "siteId": "…", "siteCode": "CH-ECO-UV18",
  "holderUserId": "…", "holderName": "Karim Z.", "number": "DEC-002", "amount": 12500.50, "date": "2026-11-26",
  "categoryId": "…", "categoryNameFr": "Transport et déchargement", "categoryNameAr": "النقل والتفريغ",
  "tierId": null, "beneficiaryName": "Transporteur Kappa", "note": null, "noProofReasonCode": null,
  "status": "Submitted", "review": null, "holderReply": null, "cancellation": null,
  "photoCount": 1, "pendingPhotoCount": 0, "marks": [],
  "movedTo": null, "movedFrom": null,
  "version": "…", "createdAt": "…", "createdByName": "…", "updatedAt": null, "updatedByName": null }
```
- `dispute` = `{ reasonCode, note, receivedAmount, byName, at }` ; `review` = `{ reasonCode, note, byName, at }` ; `cancellation` = `{ reasonCode, note, byName, at }` ; `movedTo` / `movedFrom` = `{ expenseId, cashBoxId, siteCode, number }` ; `lastCount` (3) = `{ number, date, difference, treatment }`.
- `CashExpenseDetailResponse` = réponse + `photos[]` (`{ id, contentStatus, sizeBytes, takenAt, createdAt, createdByName }`) + `history[]` (`{ id, type, fromStatus, toStatus, reasonCode, reasonNote, changes[], actorName, occurredAt, deviceAt, source }`).
- `CashBoxDetailResponse` = `{ cashBox, pendingTransfers[], expensesToComplete[], recentlyRejected[], closureBlockers? }` (`expensesToComplete` = `NeedsInfo` ; `recentlyRejected` = 10 au plus ; `closureBlockers` présent avec `Manage`, caisse ouverte).

## 4. Endpoints
Codes communs non répétés : 400 `VALIDATION`, 401, 403 `INTERDIT`, 404 `INTROUVABLE`, 429, 500, 503.

### Caisses
| Passe | Route | Permission | Requête | Réponses et règles |
|---|---|---|---|---|
| 1A | GET `/cash-boxes/mine` | View | `includeClosed` | `{ items: CashBoxResponse[], totalBalance }` : mes caisses visibles ; total des caisses ouvertes |
| 1A | GET `/cash-boxes/{boxId}` | View | | `CashBoxDetailResponse` |
| 1A | GET `/cash-boxes/{boxId}/ledger` | View | `page, pageSize, month, from, to, kind, categoryId, status, noProof` | page de lignes, plus récentes d'abord : `{ kind: "Funding"\|"Return"\|"Expense"\|"CountAdjustment", id, number, date, categoryId?, categoryNameFr?, beneficiaryName?, amount, effect, balanceAfter, status, marks[], createdAt }`. `effect` signé, 0 si la ligne ne compte pas ; `balanceAfter` calculé sur le journal **complet**, avant filtres |
| 1A | GET `/cash-holders` | View + (ViewAll ou Control) | `siteId, includeClosed, page, pageSize, sort` (`holderName`, `-balance`) | `{ items: [{ holderUserId, holderName, openBoxCount, receivedAmount, returnedAmount, spentAmount, balance, available, toControlCount, toControlAmount, rejectedAmount, marks[], boxes: CashBoxResponse[] }], page, pageSize, totalCount, totals }`. `totals` porte sur tout le filtre. Caisses visibles seulement ; ouvertes sauf `includeClosed` |
| 1A | GET `/cash-boxes/filters` | idem | | `{ holders: [{userId, fullName}], sites: [{siteId, code, name, nameAr}] }` des caisses visibles |
| 1A | GET `/cash-boxes/eligible-holders` | Manage | | `{ items: [{ userId, fullName, sites: [{siteId, code, name, nameAr}] }] }` : chefs actifs, chantiers affectés non archivés **sans caisse ouverte** |
| 1A | POST `/cash-boxes` | Manage | `{ clientId, clientCreatedAt?, holderUserId, siteId, amount, date, paymentMode, reference?, note?, lowBalanceThreshold? }` | 201 ou 200 `CashBoxDetailResponse` (caisse + première alimentation à confirmer, avec le même `clientId`). Réglage `Cash:AllowOpening` faux (défaut hors développement) : 403 `INTERDIT`. 422 `CAISSE_DEJA_OUVERTE`, `CHEF_NON_AFFECTE`, `CHANTIER_ARCHIVE` ; titulaire non `ChefChantier` ou inactif : 400 (`errors.holderUserId`) ; date future : 400 `DATE_INVALIDE`. `date` absente = aujourd'hui (Algérie) |
| 1A | PUT `/cash-boxes/{boxId}/threshold` | Manage | `{ version, lowBalanceThreshold }` | 200 ; 409 `CONFLIT_VERSION` |
| 1B | POST `/cash-boxes/{boxId}/close` | Manage | | 200 (déjà clôturée : 200 sans effet). 422 `CLOTURE_IMPOSSIBLE` avec `errors` : `balance` (montant restant), `pendingTransfers`, `expensesToControl`, `declaredCount` (numéros) |

### Alimentations et restitutions (réponse : `{ transfer, cashBox }`)
| Passe | Route | Permission | Requête | Règles |
|---|---|---|---|---|
| 1A | POST `/cash-boxes/{boxId}/fundings` | Manage | `{ clientId, clientCreatedAt?, amount, date, paymentMode, reference?, note? }` | 201 ou 200. Le solde ne change pas ; le chef confirme toujours. Date future : `DATE_INVALIDE`. Titulaire désactivé : 422 `TITULAIRE_DESACTIVE`. Auteur = titulaire : 403 `INTERDIT` |
| 1A | POST `.../fundings/{id}/confirm` | Use | `{}` | titulaire. Déjà confirmée : 200. Contestée ou annulée : 422 `TRANSITION_INTERDITE` |
| 1A | POST `.../fundings/{id}/dispute` | Use | `{ reasonCode, reasonNote?, receivedAmount? }` | depuis À confirmer seulement |
| 1A | POST `.../fundings/{id}/cancel` | Manage | `{ reasonNote }` | depuis À confirmer ou Contestée ; confirmée : `TRANSITION_INTERDITE` |
| 1B | POST `/cash-boxes/{boxId}/returns` | Use | comme une alimentation | 422 `MONTANT_SUPERIEUR_AU_DISPONIBLE` (disponible de **cette** caisse) |
| 1B | POST `.../returns/observed` | Manage | idem + `reasonNote` | créée **confirmée**, `observedByDirection: true` ; même limite |
| 1B | POST `.../returns/{id}/confirm` | Manage | `{}` | jamais par son auteur (`AUTO_CONTROLE_INTERDIT`) |
| 1B | POST `.../returns/{id}/dispute` | Manage | `{ reasonNote }` | |
| 1B | POST `.../returns/{id}/cancel` | View | `{ reasonNote }` | titulaire (À confirmer ou Contestée) ; ou `Manage` si Contestée ; sinon 403 |

Une transition vers l'état déjà atteint répond 200 sans effet (double appui).

### Dépenses (réponse d'écriture : `{ expense: CashExpenseDetailResponse, cashBoxes: CashBoxResponse[] }`)
| Passe | Route | Permission | Requête | Règles |
|---|---|---|---|---|
| 1A | GET `/cash-boxes/{boxId}/expenses/{id}` | View | | `CashExpenseDetailResponse` |
| 1A | POST `/cash-boxes/{boxId}/expenses` | Use | `{ clientId, clientCreatedAt?, amount, date, categoryId, tierId?, beneficiaryName?, note?, noProofReasonCode?, withPhoto }` | 201 ou 200. Voir « Règles de saisie » |
| 1A | PUT `.../expenses/{id}` | Use | `{ version, amount, date, categoryId, tierId, beneficiaryName, note, noProofReasonCode, withPhoto }` | **remplacement complet**. `Submitted` ou `NeedsInfo` (le statut ne change pas), sinon `TRANSITION_INTERDITE` ; 409 si `version` périmée |
| 1A | POST `.../expenses/{id}/cancel` | Use | `{ reasonCode, reasonNote? }` | `Submitted`, `NeedsInfo` |
| 1B | POST `.../expenses/{id}/resubmit` | Use | `{ reply? }` | `NeedsInfo` → `Submitted` |
| 1B | POST `.../expenses/{id}/move` | Use | `{ targetCashBoxId, newClientId, tierId? }` | atomique : l'originale passe `Cancelled` (`WrongBox`), une nouvelle `Submitted` naît sur la cible (autre caisse **ouverte** du même titulaire), nouveau numéro du chantier cible, photos **rattachées à la nouvelle**. Personne absente du chantier cible : 422 `OUVRIER_NON_AFFECTE`. Renvoi du même `newClientId` : 200. `expense` = la nouvelle ; `cashBoxes` = les deux |
| 1A | GET `/cash-expenses/check` | Use | `date` (obligatoire) ; `amount?, categoryId?, tierId?, beneficiaryName?, excludeExpenseId?` | `{ duplicates: [{ expenseId, cashBoxId, siteCode, number, amount, date }], advancesThisMonth }` sur **toutes mes caisses**. `duplicates` (vide sans `amount` et `categoryId`) : dépense non annulée de même montant, date et catégorie, et même bénéficiaire quand les deux en ont un ; `advancesThisMonth` (mois de `date`, dépenses comptées) seulement avec `tierId`. Jamais bloquant |
| 1B | GET `/cash-expenses` | Control | `status` (défaut `Submitted`), `holderUserId, siteId, categoryId, from, to, page, pageSize, sort` (`date` défaut, `-date`, `-amount`) | page de `CashExpenseResponse` visibles, plus anciennes d'abord ; **mes propres dépenses exclues** |
| 1B | POST `.../expenses/{id}/approve` | Control | `{ version }` | `Submitted`, `NeedsInfo` → `Approved` |
| 1B | POST `.../expenses/{id}/request-info` | Control | `{ version, reasonNote }` | `Submitted` → `NeedsInfo` |
| 1B | POST `.../expenses/{id}/reject` | Control | `{ version, reasonCode, reasonNote? }` | `Submitted`, `NeedsInfo` → `Rejected` |
| 1B | POST `.../expenses/{id}/undo-review` | Control | `{ version, reasonNote }` | `Approved`, `Rejected` → `Submitted` |
| 1B | POST `/cash-expenses/approve` | Control | `{ items: [{ expenseId, version }] }` (1 à 50) | 200 `{ results: [{ expenseId, status: "applied"\|"duplicate"\|"rejected", code? }] }`, une transaction par dépense |

**Contrôle concurrent** : si la cible est déjà atteinte **par moi** : 200 ; sinon `version` périmée : 409 `CONFLIT_VERSION` avec `current`. Le web affiche « Déjà contrôlée » si `current.status` est contrôlé, sinon « Modifiée entre-temps » avec la nouvelle valeur.

**Règles de saisie** (création, correction, déplacement)
- Montant > 0, 2 décimales au plus. Date complète, jamais future (Algérie) : `DATE_INVALIDE`. Aucune limite dans le passé.
- Catégorie obligatoire et connue (une catégorie désactivée entre-temps est acceptée à l'arrivée hors ligne ; refusée en REST : 400 `errors.categoryId`).
- `requiresPerson` : `tierId` obligatoire (400 `errors.tierId`), personne affectée au chantier de la caisse à la date de la dépense, sinon 422 `OUVRIER_NON_AFFECTE` ; `beneficiaryName` rempli par le serveur. Sinon `tierId` refusé (400).
- `requiresNote` : `note` obligatoire.
- `noProofReasonCode` absent, `withPhoto` faux et aucune photo : 422 `JUSTIFICATIF_OU_MOTIF_OBLIGATOIRE`.
- Dépassement du solde : **jamais** un refus.

### Photos de justificatif (ADR 0025)
| Passe | Route | Permission | Règles |
|---|---|---|---|
| 1A | POST `/cash-boxes/{boxId}/expenses/{id}/photos` | Use | `{ clientId, clientCreatedAt?, takenAt, contentType, sizeBytes, sha256 }` → 201 ou 200 `CashPhotoResponse`. Dépense `Submitted`, `NeedsInfo`, `Approved`, sinon `TRANSITION_INTERDITE`. 6e photo : 422 `PHOTOS_TROP_NOMBREUSES` |
| 1A | PUT `/cash-photos/{photoId}/content` | Use | corps JPEG ; mêmes contrôles et codes que les photos de bon (413, 415, 409 `PHOTO_DEJA_ENVOYEE`) ; limite de corps 6 Mo |
| 1A | GET `/cash-photos/{photoId}/content` | View | visibilité de la caisse, sinon 404 ; `nosniff`, `Cache-Control: private, no-cache`, `ETag` |
| 1A | DELETE `/cash-boxes/{boxId}/expenses/{id}/photos/{photoId}` | Use | suppression logique, 204, idempotent. `Submitted`, `NeedsInfo` seulement ; dernière photo d'une dépense sans motif : `JUSTIFICATIF_OU_MOTIF_OBLIGATOIRE` |

`CashPhotoResponse` = `{ id, clientId, expenseId, cashBoxId, siteId, takenAt, contentType, sizeBytes, contentStatus, version, createdAt }`. Les routes `/sites/{siteId}/photos/...` répondent 404 pour une photo de dépense.

### Catégories, réglages, avances
| Passe | Route | Permission | Contenu |
|---|---|---|---|
| 1A | GET `/cash-categories?includeInactive` | View | `{ items: [{ id, nameFr, nameAr, requiresPerson, requiresNote, systemCode, sortOrder, isActive, version }] }` |
| 3 → livré le 2026-12-25 | POST `/cash-categories`, PUT `/cash-categories/{id}`, POST `/cash-categories/{id}/deactivate` et `/activate` | CashCategories.Update (Admin, Direction **et ChefChantier**, qui gère les catégories depuis « Nouvelle dépense ») | nom français unique (422 `CATEGORIE_EXISTANTE`) ; « supprimer » = désactiver, jamais de suppression réelle ; `systemCode` non modifiable ; « Avance ouvrier » (système) ne se désactive pas et exige toujours une personne (422 `CATEGORIE_SYSTEME`) |
| 1A | GET `/settings/cash` | View | `{ openingEnabled, oldExpenseDays: 7, largeAmountThreshold: null, maxPhotosPerExpense: 5, maxPhotoBytes, noteMaxLength: 200, beneficiaryMaxLength: 100, referenceMaxLength: 50, reasons: {...} }` |
| 1B | GET `/cash-advances` | View | `month` (`AAAA-MM`, obligatoire), `siteId, holderUserId, tierId, q`. `ViewAll` : tout ; titulaire : ses caisses ; sinon 403 |
| 1B | GET `/payroll/cash-advances` | Payroll.View | mêmes paramètres, toutes les caisses |

Réponse des avances : `{ month, total, rejectedTotal, items: [{ tierId, fullName, total, rejectedTotal, sites: [{ siteId, siteCode, total, rejectedTotal }] }] }` ; `total` = `Submitted` + `NeedsInfo` + `Approved` avec une personne, par **date de la dépense** ; `Cancelled` exclues.

Les réponses de caisse portent `Cache-Control: no-store`.

### Lot 3
| Route | Permission | Contenu |
|---|---|---|
| POST `/cash-boxes/{boxId}/counts/preview` | Use ou Manage (service ; attribut `View`) | `{ countedAmount }` → `{ expectedAmount, countedAmount, difference }` ; `expectedAmount` = disponible. N'écrit rien |
| POST `/cash-boxes/{boxId}/counts` | Use | `{ clientId, countedAmount, expectedAmount, explanation? }` ; explication obligatoire si écart ; attendu changé depuis l'aperçu : 409 ; alimentation à confirmer : 422 `TRANSITION_INTERDITE` (`errors.pendingTransfers`) ; déjà un comptage déclaré : 422 `COMPTAGE_EN_COURS` |
| POST `.../counts/observed` | Manage | idem + `reasonNote` |
| POST `.../counts/{id}/validate` | Manage | `{ treatment?, reasonNote? }` ; écart non nul : les deux obligatoires, aucun défaut. `Adjust` ajoute **l'écart** au solde courant |
| POST `.../counts/{id}/refuse` · `cancel` | Manage · Use | `{ reasonNote }` |
| GET `/cash-boxes/{boxId}/counts` | View | page, `from, to` ; `envelopeWarning` si deux écarts opposés égaux chez le même chef le même jour |
| GET `/cash-summary` | ViewAll | `from, to` (complètes, ordonnées, sinon `DATE_INVALIDE`), `groupBy` (`holder`, `site`, `box`, `category`) : dépensé, approuvé, à contrôler, rejeté, sans reçu (nombre et montant) ; caisses clôturées comprises |
| GET `/cash-boxes/{boxId}/statement` | View ; `ViewAll` ou titulaire | `from, to, format` (`json` pour l'impression, `xlsx`) : solde d'ouverture, lignes, solde de fin ; 5 000 lignes |

## 5. Changements sur l'existant (additifs sauf refus nouveaux)
| Route | Changement (passe 1A) |
|---|---|
| Retrait d'un membre d'un chantier | 422 `CAISSE_OUVERTE_SUR_CHANTIER`, `errors.cashBoxes` = `["CH-ECO-UV18 / CAI-001"]` |
| Archivage d'un chantier | même refus, toutes les caisses ouvertes du chantier |
| `PUT /users/{id}` avec changement de rôle | même refus, caisses ouvertes de l'utilisateur ; la désactivation reste permise |

## 6. Codes d'erreur
| Code | HTTP | Cas |
|---|---|---|
| `CAISSE_DEJA_OUVERTE` | 422 | caisse ouverte pour ce chef sur ce chantier |
| `CHEF_NON_AFFECTE` | 422 | titulaire non affecté au chantier |
| `CAISSE_OUVERTE_SUR_CHANTIER` | 422 | retrait, changement de rôle ou archivage bloqué |
| `CAISSE_CLOTUREE` | 422 | écriture sur une caisse clôturée |
| `TITULAIRE_DESACTIVE` | 422 | alimentation d'un titulaire désactivé (web en 1A, push au lot 2) |
| `JUSTIFICATIF_OU_MOTIF_OBLIGATOIRE` | 422 | ni photo ni motif |
| `AUTO_CONTROLE_INTERDIT` | 422 | contrôle de sa propre dépense ou confirmation de son propre transfert |
| `MONTANT_SUPERIEUR_AU_DISPONIBLE` | 422 | restitution trop grande |
| `CLOTURE_IMPOSSIBLE` | 422 | blocages détaillés dans `errors` |
| `COMPTAGE_EN_COURS` | 422 | lot 3 |
| `CATEGORIE_EXISTANTE` | 422 | livré le 2026-12-25 |

Réutilisés : `DATE_INVALIDE`, `TRANSITION_INTERDITE`, `CONFLIT_VERSION`, `CHANTIER_ARCHIVE`, `OUVRIER_NON_AFFECTE`, `PHOTOS_TROP_NOMBREUSES` (texte généralisé : « Le nombre maximal de photos est atteint »), `PHOTO_DEJA_ENVOYEE`, `FICHIER_TROP_GROS`, `TYPE_FICHIER_REFUSE`, `ERREUR_TEMPORAIRE`. Textes français et arabes : section « Messages » de la story.

## 7. Synchronisation (passe 2, ADR 0026)
### Pull `GET /sync/changes` (entités ajoutées, ignorées par un ancien client)
Aucune fenêtre d'ancienneté.
| `entity` | Titulaire (`CashBoxes.Use`) | Direction (`CashBoxes.Manage`) | `siteId` | `data` | Pierres tombales | Rang |
|---|---|---|---|---|---|---|
| `cashCategory` | toutes | aucune | `null` | catégorie | non | 1 |
| `sitePerson` | ses chantiers | aucune | chantier | `{ id, siteId, tierId, fullName, trades: [{nameFr, nameAr}], isActive }` ; `id` = affectation | oui | 1 |
| `cashBox` | ses caisses, chantiers affectés | caisses **ouvertes**, sans filtre d'affectation | chantier | titulaire : `CashBoxResponse` ; direction : **forme réduite** `{ id, number, siteId, siteCode, siteName, siteNameAr, holderUserId, holderName, status, version }`, **aucun montant** | direction : à la clôture | 2 |
| `cashTransfer` | ceux de ses caisses | **alimentations** des caisses ouvertes | chantier | `CashTransferResponse` | non | 3 |
| `cashExpense` | les siennes | aucune | chantier | `CashExpenseResponse` sans la marque `PossibleDuplicate` ni historique | non | 3 |
| `cashPhoto` | les siennes | aucune | chantier | `CashPhotoResponse` | oui | 4 |

L'entité `photo` reste **inchangée** (photos de bon seulement). Sur le téléphone, les lignes de caisse n'ont pas de clé étrangère vers le chantier et ne sont jamais nettoyées comme orphelines (la direction reçoit des chantiers qu'elle n'a pas ; le code et le nom sont dans la ligne). La pierre tombale `site` supprime les personnes du chantier et, **sans** `CashBoxes.Manage`, ses lignes de caisse. La pierre tombale `cashBox` supprime aussi ses transferts reçus (jamais les saisies en attente).

### Push `POST /sync/push`
`siteId` de l'opération = chantier de la caisse `cashBoxId` (différent : `rejected` `INTROUVABLE`). Chaque `payload` porte `cashBoxId` et peut porter `clientCreatedAt`. Une ligne créée hors ligne se désigne par `expenseClientId` ou `transferClientId`.

| `entity` / `operation` | `payload` (en plus de `cashBoxId`) | Passe REST équivalente |
|---|---|---|
| `cashExpense` / `create` | corps de la création REST (le `clientId` est celui de l'opération) | POST expenses |
| `cashExpense` / `update` | `expenseId\|expenseClientId`, `changes`, `base` sur : `amount`, `date`, `categoryId`, `tierId`, `beneficiaryName`, `note`, `noProofReasonCode` ; `withPhoto` | ADR 0011 : trois valeurs, tout ou rien |
| `cashExpense` / `transition` | `expenseId\|expenseClientId`, `action`: `cancel` (`reasonCode`, `reasonNote`), `resubmit` (`reply`), `move` (`targetCashBoxId`, `newExpenseClientId`, `tierId?`) | |
| `cashTransfer` / `create` | `kind` (obligatoire) : `Funding` (`CashBoxes.Manage`) ou `Return` (`CashBoxes.Use`, titulaire) ; `amount`, `date` (obligatoire), `paymentMode`, `reference`, `note` | POST fundings, POST returns |
| `cashTransfer` / `transition` | `transferId\|transferClientId`, `action` (titulaire) : alimentation `confirm` ou `dispute` (`reasonCode`, `reasonNote`, `receivedAmount`) ; restitution `cancel` (`reasonNote`). Toute autre combinaison : `rejected` | |
| `cashPhoto` / `create` | `expenseId\|expenseClientId`, `takenAt`, `contentType`, `sizeBytes`, `sha256` | puis `PUT /cash-photos/{id}/content` |
| `cashPhoto` / `transition` | `photoId\|photoClientId`, `action`: `remove` | DELETE photo |

- Seule action de la direction par le push : **créer une alimentation**. Annuler, ouvrir, contrôler et clôturer restent en REST (web). Refus d'une alimentation : `rejected` avec `CAISSE_CLOTUREE`, `TITULAIRE_DESACTIVE` ou `INTERDIT` (droit retiré).
- Les handlers de caisse vérifient les droits par `CashAccess`, jamais par `ISiteAccess`.
- `resource` (`applied`, `duplicate`) et `current` (`conflict`) : `{ expense?, previousExpense?, transfer?, cashBoxes: [] }`, formes de synchronisation (pour la direction, `cashBoxes` en **forme réduite**, sans montant) ; le téléphone applique les caisses par `version`. `cashPhoto` : `CashPhotoResponse`.
- `create` refusé : `rejected` (dont `CAISSE_CLOTUREE`). `update` et `transition` sur un état changé (contrôlée, annulée, clôturée, champ modifié) : `conflict` avec `TRANSITION_INTERDITE`, `CAISSE_CLOTUREE` ou `CONFLIT_VERSION` + `conflictFields`. Cible déjà atteinte : `duplicate`. Journal `SyncOperationLog` pour tout ce qui n'est pas `create`.
- Dépendances (`retry` en chaîne) : `cashBoxId`, `targetCashBoxId`, `expenseId`, `expenseClientId`, `newExpenseClientId`, `transferId`, `transferClientId`, `photoId`, `photoClientId`.
- `GET /settings/cash` n'est appelé par le mobile **que** s'il a `CashBoxes.View` (un 403 interromprait la synchronisation).

## 8. Écarts et précisions décidés par le backend (passe 1A)
À valider par l'architecte ; le web (1A.6) en dépend. Chaque point est couvert par un test.

**Réponses**
1. **Champs absents en 1A** (ajouts additifs aux passes 1B et 3) : `lastCount` et `movedTo` / `movedFrom` des réponses, marques `BeforeCount`, ligne de journal `CountAdjustment`. `CashExpenseResponse` écrit toujours tous ses champs (nuls compris) ; `review` et `holderReply` existent déjà (lus par la fiche) mais ne sont posés qu'en 1B.
2. **`closureBlockers`** (fiche d'une caisse) : `{ balance, pendingTransfers: ["ALM-002"], expensesToControl: ["DEC-003"] }` (numéros) ; `declaredCount` arrive au lot 3. Présent avec `CashBoxes.Manage` sur une caisse ouverte, `null` sinon.
3. **`pendingTransfers`** de la fiche = alimentations **À confirmer et Contestées** (celles que la direction doit encore traiter) ; `pendingFundingAmount` de la caisse ne compte que les À confirmer.
4. **`ledger`** : `marks` d'une alimentation = `["PossibleDuplicate"]` au plus ; `status` = statut du transfert ou de la dépense selon `kind` ; `status` inconnu : 400 `errors.status`.
5. **`GET /roles/permissions`** : `reservedToDirection` est **obligatoire** dans le schéma. `POST` et `PUT /roles` ajoutent `CashBoxes.View` d'office quand `CashExpenses.Control` est donné, et refusent une permission « Direction seulement » pour tout autre rôle que Direction (400 `errors.permissions`).
6. `beneficiaryName` d'une dépense payée à une **personne** choisie est le nom de la fiche (jusqu'à 150 caractères) ; le texte libre reste limité à 100.

**Saisie et règles**
7. **Dates** : une date de **corps** absente, incomplète ou future donne 400 `DATE_INVALIDE`. Une date de **requête** (`from`, `to`, `date` de `/cash-expenses/check`) mal formée donne 400 `VALIDATION` (liaison des paramètres, comme les autres listes) ; absente de `check` : `DATE_INVALIDE`. `date` et `paymentMode` sont obligatoires pour une alimentation ; à l'ouverture, `date` est facultative (aujourd'hui, heure d'Algérie) et `paymentMode` obligatoire.
8. **Montant** : plus grand montant d'une ligne = **999 999 999 999,99** (garde technique : les sommes tiennent dans `decimal(18,2)`), au-delà 400 `errors.amount`. Trois décimales ou plus : 400, jamais d'arrondi.
9. **Personne payée** (H-ARCH-CAI-06) : acceptée si elle est **affectée au chantier de la caisse**, ou si son affectation n'a été retirée qu'à la date de la dépense ou après. Une affectation saisie **après** la date de la dépense est acceptée (c'est ce qui permet de rattacher un « journalier occasionnel », CA-CAI-005.10). Sinon 422 `OUVRIER_NON_AFFECTE`.
10. **Catégorie désactivée** : refusée à la création (400 `errors.categoryId`), gardée par une correction qui ne la change pas.
11. **Contestation** : `receivedAmount` n'est lu qu'avec le motif `WrongAmount` (obligatoire, > 0, 2 décimales) ; ignoré avec un autre motif.
12. **Correction** (`PUT`) : si aucun champ ne change, rien n'est écrit (ni historique, ni nouvelle `version`). La `version` d'une dépense change aussi à l'ajout ou au retrait d'une photo.
13. **Rejeu d'un état déjà atteint** (confirmer une alimentation confirmée, annuler une annulée, retirer une photo retirée) : 200 ou 204 sans effet, même si la caisse est clôturée depuis.

**Idempotence et photos**
14. Un `clientId` déjà reçu pour **une autre caisse, même d'un autre chantier**, donne 400 `errors.clientId` (index sur `ClientId` seul en plus de `(chantier, ClientId)`). Même règle à l'ouverture : l'alimentation initiale porte le `clientId` de la caisse.
15. Photo de dépense : l'événement d'historique `PhotoAdded` s'écrit à la **réception du fichier** (comme les photos de bon), pas à la déclaration ; `PhotoRemoved` au retrait. Un `clientId` de photo **retirée** n'est pas réutilisable : 400 `errors.clientId`. Les photos en attente comptent dans les 5 permises et **n'expirent jamais**.
16. `POST .../photos` réutilise le schéma `CreatePhotoRequest` des bons (même corps). Une photo de dépense est **introuvable (404)** par les routes `/sites/{siteId}/photos/...` et **absente** de la synchro `photo` (aucune pierre tombale non plus).

**Droits**
17. Visibilité stricte du contrat : sans `ViewAll`, une caisse n'est visible que de son titulaire affecté ou d'un contrôleur affecté. Une direction à qui l'on retirerait `ViewAll` tout en gardant `Manage` ne verrait donc plus les caisses : donner les deux ensemble. L'ouverture exige que la nouvelle caisse soit visible de son auteur (sinon 404).
18. `GET /cash-holders`, `/cash-boxes/filters` : 403 `INTERDIT` sans `ViewAll` ni `Control`.
19. Le retrait d'affectation, le changement de rôle et l'archivage sont refusés **sous le même verrou** que l'ouverture (aucune course) ; `errors.cashBoxes` liste `CH-ECO-UV18 / CAI-001`.

**Exploitation**
20. `Cash:AllowOpening` : `false` dans `appsettings.json`, `true` dans `appsettings.Development.json`. La variable d'environnement est `Cash__AllowOpening`.
21. **À traiter par devops / architecte** : `GET /cash-expenses/check?...&amount=...&beneficiaryName=...` met un montant et un nom dans l'adresse. L'application ne journalise pas la chaîne de requête (testé), mais un proxy (nginx) la met dans son journal d'accès par défaut : retirer la chaîne de requête de ce journal pour cette route, ou en faire un `POST` (changement de contrat, ADR).
22. Migration `AddCashBoxes` : le retour arrière est **refusé** (message clair, rien n'est supprimé) dès qu'une caisse ou un justificatif de dépense existe ; les compteurs `CAI`, `ALM`, `DEC`, `RET`, `ARR` sont créés pour les chantiers existants.
