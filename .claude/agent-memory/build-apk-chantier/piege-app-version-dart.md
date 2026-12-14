---
name: piege-app-version-dart
description: build-apk-prod.sh ne met pas à jour app_version.dart ; l'aligner AVANT le build sinon l'APK affiche l'ancienne version
metadata:
  type: project
---

`scripts/build-apk-prod.sh` ne met à jour que `pubspec.yaml` (après le build), pas `chantier-mobile/lib/core/config/app_version.dart`, qui est compilé dans l'APK et affiché dans les réglages.

**Why:** le 2026-12-14, le build 1.0.3+4 affichait 1.0.2+3 et a dû être refait en 1.0.3+5. `test/core/config/app_version_test.dart` exige l'égalité avec `pubspec.yaml`.

**How to apply:** avant de lancer le script, écrire dans `app_version.dart` la version qui sortira (`X.Y.Z+N`, N = build actuel + 1) ; après le build, lancer ce test. Vérifier d'abord que le script ne le fait pas lui-même depuis.
