# Projet : gestion de chantier BTP

Application de suivi de chantier (écoles, logements, équipements publics, Algérie) pour chefs de chantier,
chefs d'équipe, conducteurs de travaux, achats et direction.
Usage principal : **téléphone, sur le terrain, réseau faible ou absent, en plein soleil, parfois avec des gants**.

## Stack
| Partie | Technologie | Utilisateurs |
|---|---|---|
| Backend | .NET 10 LTS : ASP.NET Core, EF Core 10, C# 14 | API REST, règles métier, calculs, synchronisation |
| Web | React 19.x + TypeScript | Back-office : conducteur de travaux, achats, direction, administration |
| Mobile | Flutter (Dart 3) | Saisie terrain hors ligne : chef de chantier, chefs d'équipe |

- Versions exactes : lire `global.json`, `*.csproj`, `Directory.*.props`, `package.json`, `pubspec.yaml`. Ne jamais supposer.
- Rester sur .NET 10 (LTS, supporté jusqu'en novembre 2028). Aucune montée de version majeure (.NET, React, Flutter)
  ni nouvelle bibliothèque structurante sans ADR validé (`docs/adr/`).

## Règle n°1 : l'existant d'abord
Le projet existe déjà. Avant d'écrire : lire la structure, puis 2 ou 3 fichiers du même type que celui à créer,
et **imiter les conventions en place** (architecture, nommage, langue du code, bibliothèques, style de tests).
Aucune réorganisation, aucun renommage massif, aucune réécriture « parce que c'est mieux » sans ADR.

## Règle n°2 : parité mobile (décision de l'utilisateur, 2026-12-22)
**Toute fonctionnalité qui existe dans le projet (backend ou web) doit aussi exister dans l'application mobile.**
- À chaque ajout ou modification d'une fonctionnalité (écran, formulaire, action, règle, champ), faire **dans la même tâche**
  le changement équivalent côté Flutter (`chantier-mobile/`) : écran ou formulaire, libellés français + arabe, droits, tests.
  Ne jamais livrer une fonctionnalité « web seulement » ni la reporter à plus tard sans l'accord explicite de l'utilisateur.
- Pas d'exception de principe (administration, rapports, gestion des données de référence : tout y passe). Si un cas semble
  impossible ou absurde sur téléphone, le dire à l'utilisateur et attendre sa décision ; ne pas décider seul de l'omettre.
- Le mobile peut être en ligne seulement pour une fonctionnalité qui ne s'y prête pas hors ligne, comme les écrans d'équipe actuels.
- Avant de conclure, comparer la liste des écrans/actions web avec le mobile pour la zone touchée et signaler tout écart restant.
- **Mêmes rôles des deux côtés** (décision du 2026-12-26) : une fonction présente sur le web et le mobile suit les mêmes droits (`RolePermissionMatrix`) ; ne jamais ouvrir sur un côté ce que l'autre refuse.
  Écarts restants et ordre de rattrapage : `docs/plans/parite-mobile.md`.

## Règle n°3 : parité web (décision de l'utilisateur, 2026-12-23)
**Tout ce que l'on peut faire dans l'application mobile doit aussi pouvoir se faire dans le back-office web.**
- Même principe que la règle n°2, dans l'autre sens : un ajout côté mobile s'accompagne, dans la même tâche, de l'équivalent web.
- Seule exception : ce qui n'a de sens que hors ligne (file d'envoi, conflits, caméra du téléphone). Le dire à l'utilisateur au lieu de décider seul.
- État de l'analyse et plan : `docs/plans/parite-web.md`.

## Le métier en une phrase
« Ce qui n'est pas écrit n'existe pas » : chaque besoin, tâche, problème, livraison ou décision devient
**une ligne numérotée, datée, avec un responsable, une unité et un statut**.

## Règles métier non négociables (détails et exemples : skill `metier-chantier`)
1. **Unité obligatoire** sur toute quantité ; jamais d'addition d'unités différentes (m² + ml interdit).
2. **Date complète obligatoire** : refuser « ../08/2026 ».
3. **Calculs côté serveur** en `decimal` (métrés, montants, totaux, avancement) ; le client affiche, il ne fait pas foi.
4. **Montants en DZD**, 2 décimales, arrondi au centime « loin de zéro » (`MidpointRounding.AwayFromZero`).
5. **Numérotation par chantier** : DEM-001, BC-001 (bon de commande), LIV-001, T-001, PB-001, SIT-001 ; unique, générée par le serveur.
   Caisse du chef de chantier : CAI-001 (caisse), ALM-001 (alimentation), DEC-001 (décaissement), RET-001 (restitution), ARR-001 (comptage), aussi par chantier.
6. **Hors ligne d'abord** : toute création mobile porte un `clientId` (GUID) ; le serveur est idempotent.
7. **Interface français + arabe (RTL)** ; une saisie terrain prend moins de 30 secondes.
8. **Données personnelles** (téléphones, évaluations des ouvriers) : visibles seulement par les rôles autorisés, jamais dans les logs.
9. **Traçabilité** : qui a créé, modifié, validé, et quand.

## Rôles
Admin · Direction (lecture, rapports ; **écrit** sur la caisse : ouvre, alimente, contrôle, règle `docs/plans/caisse-chef-chantier.md`) · ConducteurTravaux (valide demandes et situations) · Achats (commandes, livraisons)
· ChefChantier (saisit tout sur ses chantiers) · ChefEquipe (signale besoins et problèmes, photos).
Un utilisateur ne voit que les chantiers auxquels il est affecté.

## Équipe d'agents
| Agent | Quand l'utiliser |
|---|---|
| `architecte-chantier` | État des lieux, conception, contrat d'API, plan, ADR |
| `expert-metier-chantier` | User stories, règles de calcul, critères d'acceptation, validation terrain |
| `backend-dotnet` | API .NET 10, EF Core, sécurité, synchronisation |
| `frontend-react` | Back-office web |
| `mobile-flutter` | Application terrain hors ligne |
| `qa-tests` | Tests et vérification des critères d'acceptation |
| `revue-securite-perf` | Revue sécurité et performance (ne modifie pas le code) |
| `devops-ci` | Build, CI/CD, Docker, environnements, sauvegardes |

Chaîne standard (`/fonctionnalite <nom>`) : expert-metier → architecte → backend → frontend ∥ mobile (**le mobile n'est jamais optionnel**, règle n°2)
→ qa-tests ∥ revue-securite-perf → corrections → validation métier.
Connaissances partagées : skills `metier-chantier`, `contrat-api`, `qualite-passation` (préchargés dans les agents).

## Où sont les choses
| Dossier | Contenu | Auteur |
|---|---|---|
| `docs/metier/` | User stories et critères d'acceptation | expert-metier-chantier |
| `docs/architecture/` | État des lieux, vues d'ensemble | architecte-chantier |
| `docs/plans/` | Plans de fonctionnalité | architecte-chantier |
| `docs/adr/` | Décisions d'architecture | architecte-chantier |
| `docs/api/` (ou fichier OpenAPI existant) | Contrat d'API | architecte → backend |
| `docs/qa/` | Rapports QA | qa-tests |
| `docs/revues/` | Rapports sécurité et performance | revue-securite-perf |
| `.claude/agent-memory/<agent>/` | Mémoire persistante de chaque agent | chaque agent |

## Commandes
`/etat-des-lieux` (une fois) · `/socle` (une fois, sur le projet initial) · `/fonctionnalite <nom>` · `/revue [périmètre]`

Les agents sont lancés un par un ou en parallèle, et l'orchestrateur **attend leur rapport** avant l'étape suivante
(`.claude/settings.json` désactive le mode « fork » pour permettre cette attente).
