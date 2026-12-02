# ADR 0025 : Justificatifs de dépense : l'entité `Photo` généralisée, exposée séparément

**Date :** 2026-12-01 · **Statut :** Proposée, retenue pour la passe 1A, à revoir après les tests de l'utilisateur · **Auteur :** architecte-chantier · **Complète :** ADR 0004, ADR 0013

## Contexte
Une dépense a 1 à 5 photos ou un motif. L'ADR 0013 annonçait que `Photo.DeliveryId` deviendrait facultatif. Constats dans le code : la lecture REST et `PhotoSyncSource` donnent toute photo du chantier à qui a `DeliveryPhotos.View` ; le mobile installé échoue sur une ligne `photo` sans `deliveryId` (synchro bloquée) ; `PhotoMaintenance` supprime après 7 jours une photo dont le fichier n'est pas arrivé.

## Options étudiées
| Option | Avantages | Inconvénients | Coût / risque |
|---|---|---|---|
| A. Table `CashReceipt` à part | Aucun risque pour les bons | Duplique envoi, EXIF, contrôles, maintenance, file mobile | Moyen |
| B. `Photo` généralisée, mêmes routes et même entité de synchro | Peu de code | Fuite vers les rôles des bons ; bloque les anciens téléphones | Élevé |
| C. **`Photo` généralisée en stockage, routes et entité de synchro distinctes** | Un seul circuit de fichiers ; aucun changement visible pour les bons | Filtres à ajouter partout où l'on lit `Photos` | Faible à moyen |

## Décision
**Option C.**
- `DeliveryId` nullable, `CashExpenseId` ajouté, contrainte « exactement un des deux ». `SiteId` = chantier de la dépense.
- Routes `/cash-boxes/{boxId}/expenses/{id}/photos` et `/cash-photos/{id}/content`, droits de la caisse (ADR 0024). Les routes et la source de synchro des bons filtrent `DeliveryId != null`. Synchro : entité `cashPhoto`, ignorée par un ancien client.
- Envoi en deux temps, contrôles, retrait EXIF et empreinte inchangés (la logique commune est factorisée, pas copiée).
- Une photo de dépense **n'expire jamais** ; retrait possible (suppression logique, pierre tombale) tant que la dépense n'est pas contrôlée.
- Changement de caisse : la photo est **rattachée** à la nouvelle dépense (même identifiant, même fichier), pour qu'un fichier encore en attente arrive à bon port.
- La limite de corps du proxy est relevée sur les deux routes d'envoi (la règle actuelle de `nginx.conf` ne correspond pas à la route des bons : à corriger).

## Conséquences
- Plus facile : le lot « photos » trouvera un modèle déjà à plusieurs liens.
- Plus difficile : toute nouvelle lecture de `Photos` doit choisir son lien (tests d'accès croisés) ; migration Drift qui reconstruit les tables de photos en conservant les fichiers en attente.
- À surveiller : disque ; photos jamais reçues (visibles par « Photo en attente »).
