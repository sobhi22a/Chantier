import 'package:chantier_mobile/core/l10n/formatters.dart';
import 'package:decimal/decimal.dart';

/// Montant de la caisse : `3 500,00 DZD` (ADR 0023, 0026). Texte decimal, aucune arithmetique.
String cashAmountText(Decimal amount) =>
    '${Formatters.decimal(amount.toStringAsFixed(2))} DZD';
