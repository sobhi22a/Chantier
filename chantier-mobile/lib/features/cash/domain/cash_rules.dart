import 'package:decimal/decimal.dart';

/// Regles de saisie d'un montant de caisse, verifiees avant l'enregistrement local (ADR 0023,
/// 0026). Le serveur refuse de toute facon (400 `VALIDATION`) : ce controle evite un refus bien
/// plus tard, hors ligne.
abstract final class CashRules {
  /// Montant tape au clavier numerique : « 3500 » et « 3500,50 » sont acceptes, jamais negatif ni
  /// plus de deux decimales. `null` si le texte n'est pas un montant complet.
  static Decimal? parseAmountInput(String input) {
    final text = input.trim().replaceAll(',', '.');
    if (!RegExp(r'^\d+(\.\d{1,2})?$').hasMatch(text)) return null;
    final value = Decimal.parse(text);
    return value > Decimal.zero ? value : null;
  }
}
