# ADR 0026 : Caisse hors ligne et données sensibles sur le téléphone

**Date :** 2026-12-01 · **Statut :** Proposée ; recommandation et dérogation à l'ADR 0008 retenues par l'utilisateur, à revoir après ses tests · **Auteur :** architecte-chantier · **Complète :** ADR 0009, ADR 0011 · **Déroge à :** ADR 0008 (chiffrement), ADR 0012 (portée)

## Contexte
Le chef saisit une semaine de dépenses sans réseau, sur plusieurs caisses, et choisit la personne payée dans une liste disponible hors ligne (CA-CAI-005.6). Or l'ADR 0008 exige SQLCipher avant de synchroniser des intervenants ou des téléphones, et la base actuelle n'est pas chiffrée. L'ordre d'arrivée change les marques « Dépassement », et un solde affiché entre push et pull serait faux.

## Options étudiées (données personnelles)
| Option | Avantages | Inconvénients | Coût / risque |
|---|---|---|---|
| A. SQLCipher d'abord | Respecte l'ADR 0008 à la lettre | Nouvelle bibliothèque native, migration d'une base contenant des saisies non envoyées, lot en plus | Élevé |
| B. **Nom et métier seulement, vers les seuls titulaires de caisse** | Même sensibilité que les noms des membres déjà synchronisés ; livraison directe | Noms et montants des avances lisibles sur un téléphone déverrouillé ou compromis | Faible à moyen |
| C. Liste en ligne seulement | Rien sur le téléphone | Contraire à CA-CAI-005.6 : pas d'avance sans réseau | Inacceptable |

## Décision
**Option B.**
- Synchronisés : `sitePerson` (nom, métiers) et les données de **ses** caisses (montants, bénéficiaires), avec `CashBoxes.Use` seulement. **Toujours interdits sans chiffrement** : téléphone, adresse, salaire, tarif, évaluation. Les prix commerciaux restent absents (ADR 0012) ; les montants de caisse sont les propres saisies du titulaire.
- **Direction et Admin sur mobile** (`CashBoxes.Manage`) : pour alimenter hors ligne (US-CAI-015), le téléphone reçoit les caisses **ouvertes** sous une forme réduite (titulaire, chantier, numéro) et leurs **alimentations**. Rien d'autre : **aucun solde ni total** (H-CAI-27), ni dépense, ni photo, ni bénéficiaire, ni liste de personnes, ni restitution. La réponse du push applique la même réduction. Alternatives écartées : liste en ligne seulement (pas d'alimentation sans réseau) ; synchroniser les soldes (vue d'ensemble de l'argent de l'entreprise sur un téléphone non chiffré ; à revoir si Q-CAI-14 le demande).
- Une alimentation saisie sur ce téléphone porte un `clientId`, part par le push (idempotente), ne change aucun solde et n'apparaît au chef qu'après synchronisation, à confirmer.
- Les lignes de caisse du téléphone n'ont pas de clé étrangère vers le chantier (la direction n'y est pas forcément affectée).
- Purge à la déconnexion et au retrait d'accès comme le reste ; saisies en attente et fichiers conservés pour leur seul auteur.
- Écriture : ADR 0009 et 0011 sans changement de protocole. `siteId` toujours envoyé (celui de la caisse). Les dépendances incluent la caisse, côté serveur et téléphone, pour garder l'ordre de saisie.
- La réponse d'une opération de caisse contient les caisses recalculées : le solde serveur remplace le solde provisoire sans attendre le pull.
- Le solde provisoire est un **miroir d'affichage** sur le téléphone (calcul §3, mêmes exemples en test) ; il ne fait jamais foi.
- Aucune fenêtre d'ancienneté pour la caisse. Comptages en ligne seulement.
- Pas d'ajout de personne depuis le mobile dans ce lot (H-ARCH-CAI-02).

## Conséquences
- Plus facile : saisie complète hors ligne sans nouvelle bibliothèque.
- Plus difficile : nouvelles tables à inclure dans chaque purge et cascade ; migration Drift à tester avec une file pleine.
- À surveiller : volume des dépenses par chef (revoir la fenêtre au-delà de quelques milliers) ; **SQLCipher devient obligatoire** avant tout téléphone, tarif ou évaluation sur mobile.

## Complément (2026-12-16) : suivi des caisses par la direction sur mobile
- Demande de l'utilisateur : l'administrateur suit les caisses depuis le téléphone (soldes par chef, journal, dépenses à contrôler).
- **En ligne seulement** (`CashBoxes.ViewAll` ou `CashExpenses.Control`) : lu par l'API REST, **rien n'est écrit dans la base du téléphone** ; les photos restent en mémoire. La règle « aucun solde synchronisé » ci-dessus est donc inchangée.
- Actions : contrôle des dépenses (approuver, demander un complément, rejeter, annuler le contrôle). Ouvrir, alimenter et clôturer restent sur le web.
