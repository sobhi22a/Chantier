---
name: caisse-chef-chantier
description: Caisse du chef de chantier, besoins v1.1 du 2026-12-01 ; Q-CAI-01..04 tranchées (caisse par couple chef + chantier), hypothèses H-CAI-01..25 non validées
metadata:
  type: project
---

`docs/metier/caisse-chef-chantier.md` v1.1, rédigé le 2026-12-01 (demande : « le directeur général initialise une caisse à chaque chef et veut voir comment il décaisse »).

Réponses obtenues de l'utilisateur le 2026-12-01 (règles validées) :
- Q-CAI-01 : Direction et Admin remettent l'argent et contrôlent ; le contrôle est délégable à un autre rôle.
- Q-CAI-02 : **une caisse et un solde par couple (chef, chantier)** ; l'utilisateur a écarté ma recommandation (une caisse par chef).
- Q-CAI-03 : personne obligatoire pour les avances ; retenue saisie à la main sur la paie.
- Q-CAI-04 : montant rejeté remis au solde (le chef le doit) ; la direction choisit pour chaque écart « perte » ou « à la charge du chef ».

Ajouts du 2026-12-01 (v1.2) :
- D-CAI-05 : Direction et Admin alimentent aussi depuis le mobile, hors ligne compris (lot 2, US-CAI-015) ; le chef ne voit qu'après synchronisation et confirme toujours. H-CAI-26..31 à valider.
- D-CAI-06 (provisoire, à revoir après les essais de l'utilisateur) : noms et métiers sur le téléphone ; personne absente = « Journalier occasionnel » puis correction web.
- Seule la passe 1A est lancée.

**Why:** le brouillon de plan (hypothèse d'une caisse par chef) est désormais contraire à la décision et avait deux défauts d'argent (manque validé effaçant un rejet, avances non liées à la paie).

**How to apply:** H-CAI-01..25 (dont pas de transfert direct entre caisses, refus de retrait d'affectation et d'archivage si caisse ouverte) restent à valider ; reporter les cas chiffrés dans calculs.md et les mots dans le glossaire après validation du document ; à la validation de livraison, vérifier R-01..R-19.

- Terrain à ne pas oublier : en Algérie on compte oralement en centimes (saisie en dinars à rappeler) ; beaucoup de dépenses sans reçu ; le chef avance de sa poche quand la caisse est vide ; deux caisses = deux enveloppes à ne pas mélanger.
