---
name: decisions-caisse
description: Décisions de la caisse par chef de chantier (2026-12-01) : seule la passe 1A lancée, ADR 0023-0026, recommandations à revoir après les tests de l'utilisateur
metadata:
  type: project
---

Plan `docs/plans/caisse-chef-chantier.md`, contrat `docs/api/caisse-chef-chantier.md`, ADR 0023 à 0026. Retours de l'utilisateur du 2026-12-01 : **seule la passe 1A est développée** ; 1B, 2 et 3 attendent ses tests.

Décisions de l'utilisateur (01/12/2026) : Direction et Admin remettent et contrôlent (contrôle délégable) ; une caisse par couple (chef, chantier) ; avance à une personne de la liste, retenue manuelle sur la paie ; rejet = montant revient au solde, écart de comptage « perte » ou « à la charge du chef » ; la direction alimente aussi depuis le mobile (lot 2, le chef confirme toujours ; son téléphone n'a aucun solde, H-CAI-27 de la story v1.2) ; écritures liées dans une seule transaction (unité de travail, verrou conservé) ; chaque risque d'un plan a une tâche et un test.

Retenu, à revoir après ses tests : noms et métiers sur le téléphone sans SQLCipher (déroge à l'ADR 0008) ; « Journalier occasionnel » puis correction web si la personne manque ; la Direction écrit sur la caisse. `CLAUDE.md` et le skill métier ne se modifient qu'avec son accord.

**Why:** il veut essayer la 1A puis valider ou changer le reste.
**How to apply:** après ses tests, relire les recommandations avec lui avant de lancer 1B ; mettre à jour les statuts des ADR ; pas de production avant la fin de 1B, pas d'argent réel avant la passe 2. Dans tout plan futur, un tableau de risques sans tâche ni test sera refusé. Voir [[decider-sans-questions]].

Pièges de conception constatés : `ErrorCatalogTests` interdit d'ajouter un code à `docs/api/codes-erreur.md` avant `ErrorCodes` ; une nouvelle forme de ligne dans une entité de synchro existante bloque les anciens APK (préférer un nouveau nom d'entité). Voir [[decisions-materiaux]], [[decisions-socle]].
