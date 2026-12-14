---
name: controle-routes-401
description: Sur le serveur, un 401 sans jeton ne prouve pas qu'une route API existe (une route inconnue répond aussi 401)
metadata:
  type: project
---

Sans jeton, l'API déployée répond 401 aussi bien sur une route existante que sur `/api/v1/route-inexistante` (constaté le 2026-12-14).

**Why:** un contrôle « nouvelle route = 401 » donne un faux positif si la route n'a pas été déployée.

**How to apply:** toujours sonder en parallèle une route bidon ; si elle répond 401, le dire dans le rapport et ne pas présenter le 401 comme une preuve. Autres indices : migration appliquée dans la sortie de `deploy`, appel présent dans le bundle web servi.
