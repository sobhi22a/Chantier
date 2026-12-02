# ADR 0023 : Caisse par (chef, chantier) : soldes, verrous et écritures

**Date :** 2026-12-01 · **Statut :** Proposée, retenue pour la passe 1A, à revoir après les tests de l'utilisateur · **Auteur :** architecte-chantier · **Complète :** ADR 0003

## Contexte
La direction remet des espèces à un chef pour un chantier et veut un solde exact (`docs/metier/caisse-chef-chantier.md`, Q-CAI-02 : une caisse et un solde par couple). Les écritures sont concurrentes (chef hors ligne, direction sur le web), un solde négatif est accepté mais signalé, et la vue par chef doit répondre en moins de 2 s avec 20 000 opérations.

## Options étudiées
| Option | Avantages | Inconvénients | Coût / risque |
|---|---|---|---|
| A. Solde calculé à chaque lecture (sommes) | Aucune dérive possible | La ligne de la caisse ne change pas : le téléphone ne reçoit pas le nouveau solde par la synchro ; agrégats à chaque liste | Moyen |
| B. Solde incrémenté à chaque écriture | Rapide | Dérive silencieuse à la moindre transition oubliée | Élevé |
| C. **Totaux stockés sur la caisse, recalculés en entier depuis les lignes** sous verrou, dans la transaction | Lecture et synchro simples ; une erreur se corrige au calcul suivant ; modèle déjà en place (`RequestRecalculator`) | Quelques sommes à chaque écriture | Faible |
| D. Grand livre en partie double ou journal d'événements | Rigueur comptable | Disproportionné : la comptabilité est hors périmètre | Élevé |

## Décision
**Option C.**
- Tables distinctes : `CashBox`, `CashTransfer` (alimentation et restitution, même forme, sens par `Kind`), `CashExpense`, `CashCount` (lot 3), `CashCategory`, `CashEvent` (historique). Le solde n'est écrit que par `CashBoxRecalculator` ; la formule est une fonction pure de `Chantier.Core/Cash`.
- Une caisse ouverte par (titulaire, chantier) : index unique filtré, arbitre final.
- Toute écriture prend un verrou applicatif par caisse. Ordre : `site-assign:{siteId}` → `cash-holder:{userId}` → `cash-box:{id}` croissants → compteur. L'ouverture prend les deux premiers ; le retrait d'affectation et l'archivage prennent le premier, le changement de rôle le second : aucune caisse ne s'ouvre pendant qu'on retire son titulaire.
- Journal et solde après chaque ligne : calculés à la lecture (date d'opération puis arrivée), jamais stockés.
- Numéros `CAI`, `ALM`, `DEC`, `RET`, `ARR` par chantier, par `ISiteNumbering`.
- Aucune suppression ; chaque transition et correction écrit un `CashEvent` dans la même transaction. `CashEvent` et `CashCount` ne sont pas synchronisés ; les derniers motifs utiles au terrain sont portés par la ligne elle-même.
- « Mettre sur une autre caisse » : une transaction, annulation et recréation, deux verrous.

### Unité de travail (demande de l'utilisateur : tout s'écrit ensemble)
| Option | Avantages | Inconvénients |
|---|---|---|
| Classe `UnitOfWork` et dépôts à écriture différée | Nom explicite | N'existe pas dans le projet ; double le `DbContext` d'EF Core |
| **`DbContext` + `DbTransactions.RunAsync` + `AppLocks`** | Déjà en place (matériaux), rejeu sur interblocage | La discipline doit être écrite et testée |
| Transaction seule, sans verrou | Moins de code | En `READ_COMMITTED_SNAPSHOT`, deux écritures lisent le même ancien solde : conflit de version ou solde faux |

**Retenu : la deuxième.** Toute action de caisse (transfert ou dépense, numéro, historique, totaux) tient dans **un seul** `DbTransactions.RunAsync` : verrous d'abord, relecture et idempotence, contrôles, numéro, ligne et `CashEvent`, `SaveChanges`, recalcul, `SaveChanges`, validation. Aucun `SaveChanges` hors de cette transaction, aucun second contexte, entités créées dans le bloc (rejouable). Fichier de photo : écrit avant, supprimé si la transaction échoue.

**Preuves exigées** : `CashAtomicityTests` (contrainte `CHECK` temporaire qui fait échouer la dernière écriture : aucune ligne, aucun historique, totaux inchangés, numéro non consommé) et `CashConcurrencyTests` (deux dépenses simultanées de 3 000,00 sur 5 000,00 : −1 000,00 et une seule marque ; 20 en parallèle : solde exact).

## Conséquences
- Plus facile : listes et synchro lisent la caisse telle quelle ; calculs testables sans base ; une nouvelle ligne (écart de comptage) s'ajoute à la formule.
- Plus difficile : toute nouvelle écriture doit passer par le verrou et le recalcul (tests de concurrence obligatoires) ; chaque opération renouvelle la version de la caisse.
- À surveiller : durée du recalcul au-delà de quelques milliers de lignes par caisse (index `(CashBoxId, ...)`) ; une caisse au solde négatif d'un chef parti ne se clôture qu'au lot 3.
