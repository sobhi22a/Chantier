# ADR 0024 : Droits et visibilité de la caisse

**Date :** 2026-12-01 · **Statut :** Proposée, retenue pour la passe 1A, à revoir après les tests de l'utilisateur · **Auteur :** architecte-chantier · **Complète :** ADR 0002, ADR 0005

## Contexte
Jusqu'ici le rôle décide de l'action et l'affectation du périmètre, la Direction lit seulement, et toute route d'un chantier porte `{siteId}` avec `[SiteScoped]`. La caisse change trois choses : Direction et Admin voient et gèrent **toutes** les caisses même sans affectation (H-CAI-13) ; un chef ne voit que **ses** caisses, pas celles d'un collègue du même chantier ; le contrôle peut être délégué à un autre rôle, limité à ses chantiers (Q-CAI-01).

## Options étudiées
| Option | Avantages | Inconvénients | Coût / risque |
|---|---|---|---|
| A. Routes sous `/sites/{siteId}` et `AllSites.View` donné à Direction | Convention conservée | La Direction verrait tous les chantiers partout : décision non demandée | Élevé |
| B. **Routes `/cash-boxes/...` et un seul service de visibilité** | Une règle, un endroit ; modèle de la paie | Écart au contrat commun (ressources sous le chantier) | Faible |
| C. Contrôle par rôle codé en dur | Simple | La délégation du contrôle devient impossible | Moyen |

## Décision
**Option B.**
- Routes `/api/v1/cash-boxes/...`, `/cash-expenses`, `/cash-photos`, sans `[SiteScoped]`. `CashAccess` (un seul service) : `ViewAll`, ou titulaire sur un chantier affecté, ou `CashExpenses.Control` sur un chantier affecté ; sinon 404.
- Permissions : `CashBoxes.View`, `.ViewAll`, `.Manage`, `.Use`, `CashExpenses.Control`, `CashCategories.Update`.
- `ViewAll`, `Manage` et `CashCategories.Update` ne peuvent être donnés qu'à Direction (Admin est verrouillé) : nouvel ensemble à côté de `ReservedToAdmin`. `Control` est attribuable ; l'accorder ajoute `View`.
- Le titulaire doit avoir le rôle `ChefChantier` (règle métier H-CAI-01, pas une permission).
- Personne ne contrôle sa propre dépense ni ne confirme un transfert qu'il a envoyé, quels que soient ses droits.
- **La Direction écrit** sur la caisse : exception au principe « Direction lit seulement » (retenu, à revoir après tests).
- Direction et Admin alimentent aussi **depuis le mobile** (lot 2) avec la même permission `Manage`, par le push. `CashAccess` vaut pour le REST et le push ; `ISiteAccess` n'est jamais appelé pour la caisse.
- L'ouverture de caisse est fermée par défaut hors développement (`Cash:AllowOpening`) tant que la clôture n'existe pas.

## Conséquences
- Plus facile : aucune fuite entre chefs par construction ; la délégation se règle à l'écran des rôles.
- Plus difficile : le test d'architecture des routes ne protège pas ces routes ; chaque action doit appeler `CashAccess` (tests d'accès par endpoint) ; les réponses portent le code et le nom du chantier, que la Direction ne peut pas lire ailleurs.
- À surveiller : `CLAUDE.md` et le skill `metier-chantier` à mettre à jour après accord de l'utilisateur.
