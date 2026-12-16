# ADR 0028 : Unités de mesure à libellés modifiables

**Date :** 2026-12-16 · **Statut :** Appliquée, à valider · **Complète :** ADR 0009 (unités et conversions)

## Contexte
Les unités (Mètre carré (m²), Tonne (T), Sac, Litre…) étaient figées dans le code : l'énumération `MeasureUnit` du serveur (codes `u`, `ml`, `m2`, `m3`, `kg`, `t`, `sac`, `l`, `h`, `j`, `pj`, `ft`) et des libellés écrits en dur dans le web et le mobile. L'administration demande à pouvoir corriger les noms et symboles affichés (« Mètre carré (m²) », « Tonne (T) »…) sans nouvelle version de l'application.

## Décision
- **Table `Units`** : une ligne par code d'unité (codes ci-dessus, semés au démarrage), avec nom français, nom arabe (facultatif), symbole français, symbole arabe (facultatif), état actif/inactif, audit et `Version`.
- **Les codes et les conversions restent fixes** (règle métier n°1 : jamais d'addition d'unités différentes ; sac → kg → T). Ils vivent dans le code, pas dans la table.
- **Modifiable** : nom et symbole (FR/AR), activation/désactivation. Nom unique parmi les unités (casse, accents et espaces ignorés) : `UNITE_EXISTANTE` (422).
- **Pas de création ni de suppression d'unité** : une unité créée sans code connu du serveur n'aurait ni conversion ni règle de calcul. L'ajouter demanderait de remplacer l'énumération par un référentiel de conversions — refonte hors périmètre, à décider par un ADR séparé.
- **Désactiver** une unité la retire des listes de saisie du web et du mobile (sauf si elle est déjà choisie) ; les données existantes qui l'utilisent gardent leur unité et s'affichent normalement. C'est un filtre d'écran : **l'API accepte toujours** une unité désactivée.
- **API** : `GET /api/v1/units` (`includeInactive`), `PUT /api/v1/units/{unitId}`, `POST /api/v1/units/{unitId}/activate|deactivate`. Lecture : tous les rôles (`Units.View`) ; modification : Admin (`Units.Update`).
- **Mobile** : les noms et symboles lus sont mémorisés sur le téléphone (`SharedPreferences`) et servent hors ligne ; tant que le serveur n'a rien donné, les libellés de l'application restent. Écran « Unités de mesure » dans Réglages, en ligne seulement, visible avec `Units.Update`.

- **Web** : page « Unités de mesure » (menu Catalogue, `/catalog/units`, `Units.Update`). Un libellé resté celui d'origine garde la traduction de l'application (pluriels : « 2 sacs », « كيسان ») ; un libellé modifié s'affiche tel quel.

## Conséquences
- Un renommage n'apparaît sur un téléphone qu'après sa prochaine lecture en ligne (ouverture de la page Tâches ou de l'écran Unités).
- Les exports et documents déjà produits gardent le texte d'origine.
- Les libellés mobiles en dur restent le repli tant que la table n'a pas été lue.
