# ADR 0016 : types d'ouvrage en base, utilisateurs dans la paie, prix par unité et exports

- Date : 27/11/2026
- Statut : proposé

## Contexte
L'entreprise veut tenir elle-même les types d'ouvrage, payer aussi les utilisateurs de l'application, fixer un prix par
défaut par unité et sortir la paie en Excel et en PDF.

## Décision
- **Types d'ouvrage** : même modèle que les types de local (ADR 0015). Table `SiteTypes` ; `Sites.Type` garde un code ;
  `type` devient une chaîne ; gestion sous `/api/v1/site-types` (Admin, Conducteur de travaux). Le code proposé d'un
  chantier d'un type ajouté prend ses trois premières lettres (`CH-MOS-…`).
- **Utilisateurs dans la paie** : un compte payé a une fiche `Tiers` liée (`Tiers.UserId`, même identifiant), créée au
  premier réglage. Elle n'apparaît dans aucun écran des ouvriers, n'est affectée à aucun chantier et se paie au mois.
  `GET /payroll` accepte `kind=Worker|User`.
- **Prix par unité** : table `UnitRates`, au plus un prix par unité du référentiel. Ordre retenu pour une tâche : prix
  déjà convenu, sinon prix de la personne (métier et unité), sinon prix par défaut. Droits `Payroll.View` / `Update`.
  La liste des unités reste celle du référentiel.
- **Excel** : écrit côté serveur avec `System.IO.Compression` (aucune bibliothèque ajoutée), libellés en français.
- **PDF** : impression du navigateur (« Enregistrer au format PDF »), qui compose correctement le français et l'arabe ;
  aucune bibliothèque ajoutée.

## Conséquences
- Mobile non modifié : un type d'ouvrage ajouté y est affiché par son code.
- Ajouter de nouvelles unités demanderait un ADR : conversions, matériaux, mobile et calculs en dépendent.
- Un PDF produit par le serveur (envoi automatique, archivage) demanderait une bibliothèque, donc un ADR.
