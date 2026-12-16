import 'package:flutter/painting.dart';

/// Palette « industrielle » plein soleil : noir et gris acier pour la structure, jaune (environ
/// 10 %) pour les actions et la selection. Tous les couples texte/fond depassent 4,5:1 (WCAG AA),
/// les textes principaux 7:1 (verifie par `test/core/theme/app_theme_test.dart`).
/// Jamais de texte ou d'icone jaune sur fond blanc (1,6:1).
/// Aucune information n'est portee par la couleur seule (icone + texte).
abstract final class AppColors {
  static const Color primary = Color(0xFF111111);
  static const Color onPrimary = Color(0xFFFFFFFF);

  /// Bleu nuit du logo Bativa360 : fond de la marque (ecran de connexion).
  static const Color brand = Color(0xFF000C38);
  static const Color primaryContainer = Color(0xFFE4E7EA);
  static const Color onPrimaryContainer = Color(0xFF111111);

  /// Jaune : fond des boutons principaux et des elements selectionnes, texte noir.
  static const Color accent = Color(0xFFFFC300);
  static const Color onAccent = Color(0xFF111111);

  /// Gris acier : contours seulement (3:1 sur blanc), pas de texte.
  static const Color steel = Color(0xFF8A939B);

  static const Color secondary = Color(0xFF454D54);
  static const Color onSecondary = Color(0xFFFFFFFF);
  static const Color secondaryContainer = Color(0xFFE4E7EA);
  static const Color onSecondaryContainer = Color(0xFF111111);

  static const Color surface = Color(0xFFFFFFFF);
  static const Color onSurface = Color(0xFF111111);
  static const Color onSurfaceVariant = Color(0xFF454D54);
  static const Color surfaceContainer = Color(0xFFF1F2F3);
  static const Color outline = steel;

  static const Color error = Color(0xFFB3261E);
  static const Color onError = Color(0xFFFFFFFF);
  static const Color errorContainer = Color(0xFFFFDAD6);
  static const Color onErrorContainer = Color(0xFF410002);

  /// Etats de synchronisation (toujours associes a une icone et a un texte).
  static const Color success = Color(0xFF14532D);
  static const Color successContainer = Color(0xFFD7F0DD);
  static const Color warning = Color(0xFF7A4100);
  static const Color warningContainer = Color(0xFFFFF1D9);
}
