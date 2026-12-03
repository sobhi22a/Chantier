import 'package:chantier_mobile/features/cash/domain/cash_rules.dart';
import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CashRules.parseAmountInput', () {
    test('entier et decimal, virgule ou point', () {
      expect(CashRules.parseAmountInput('3500'), Decimal.parse('3500'));
      expect(CashRules.parseAmountInput('3500,50'), Decimal.parse('3500.50'));
      expect(CashRules.parseAmountInput('3500.5'), Decimal.parse('3500.5'));
    });

    test('zero, negatif, plus de deux decimales ou texte : refuses', () {
      expect(CashRules.parseAmountInput('0'), isNull);
      expect(CashRules.parseAmountInput('-100'), isNull);
      expect(CashRules.parseAmountInput('100.123'), isNull);
      expect(CashRules.parseAmountInput('abc'), isNull);
      expect(CashRules.parseAmountInput(''), isNull);
    });
  });
}
