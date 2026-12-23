import 'package:chantier_mobile/features/cash/domain/cash_operations.dart';
import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fixtures.dart';

void main() {
  group('CashExpensePayloads.create', () {
    test(
      'categorie « avec personne » : tierId envoye, pas de motif sans justificatif',
      () {
        final payload = CashExpensePayloads.create(
          cashBoxId: 'box-1',
          draft: CashExpenseDraft(
            amount: Decimal.parse('3500.00'),
            date: DateTime.utc(2026, 11, 10),
            categoryId: 'cat-1',
            tierId: 'tier-1',
            withPhoto: true,
          ),
          now: DateTime.utc(2026, 11, 10, 8),
        );

        expect(payload['cashBoxId'], 'box-1');
        expect(payload['amount'], 3500);
        expect(payload['date'], '2026-11-10');
        expect(payload['categoryId'], 'cat-1');
        expect(payload['tierId'], 'tier-1');
        expect(payload['withPhoto'], isTrue);
        expect(payload.containsKey('noProofReasonCode'), isFalse);
      },
    );

    test('sans justificatif : motif envoye, beneficiaire libre', () {
      final payload = CashExpensePayloads.create(
        cashBoxId: 'box-1',
        draft: CashExpenseDraft(
          amount: Decimal.parse('500.00'),
          date: DateTime.utc(2026, 11, 10),
          categoryId: 'cat-2',
          beneficiaryName: 'Chauffeur',
          noProofReasonCode: 'LostReceipt',
          withPhoto: false,
        ),
        now: DateTime.utc(2026, 11, 10, 8),
      );

      expect(payload['beneficiaryName'], 'Chauffeur');
      expect(payload['noProofReasonCode'], 'LostReceipt');
      expect(payload.containsKey('tierId'), isFalse);
    });
  });

  test('CashTransferPayloads.createReturn : restitution', () {
    final payload = CashTransferPayloads.createReturn(
      cashBoxId: 'box-1',
      amount: Decimal.parse('2000.00'),
      date: DateTime.utc(2026, 11, 15),
      paymentMode: 'Cash',
      now: DateTime.utc(2026, 11, 15, 8),
    );

    expect(payload['kind'], 'Return');
    expect(payload['amount'], 2000);
    expect(payload['paymentMode'], 'Cash');
  });

  test('CashTransferPayloads.dispute : motif et montant recu', () {
    final payload = CashTransferPayloads.dispute(
      cashBoxId: 'box-1',
      ref: const CashTransferRef.server('transfer-1'),
      now: DateTime.utc(2026, 11, 2, 8),
      reasonCode: 'AmountMismatch',
      receivedAmount: Decimal.parse('18000.00'),
    );

    expect(payload['transferId'], 'transfer-1');
    expect(payload['action'], 'dispute');
    expect(payload['reasonCode'], 'AmountMismatch');
    expect(payload['receivedAmount'], 18000);
  });

  group('CashExpenseEdit.diff', () {
    test('aucun changement : vide', () {
      final row = cashExpenseRow();
      final draft = CashExpenseDraft(
        amount: row.amount,
        date: row.date,
        categoryId: row.categoryId,
        tierId: row.tierId,
        beneficiaryName: row.beneficiaryName,
        note: row.note,
        noProofReasonCode: row.noProofReasonCode,
      );

      expect(CashExpenseEdit.diff(row, draft).isEmpty, isTrue);
    });

    test('montant et categorie modifies : seuls ces deux champs', () {
      final row = cashExpenseRow();
      final draft = CashExpenseDraft(
        amount: Decimal.parse('4000.00'),
        date: row.date,
        categoryId: 'cat-autre',
        tierId: row.tierId,
        beneficiaryName: row.beneficiaryName,
        note: row.note,
        noProofReasonCode: row.noProofReasonCode,
      );

      final edit = CashExpenseEdit.diff(row, draft);

      expect(edit.changes.keys, unorderedEquals(['amount', 'categoryId']));
      expect(edit.changes['amount'], 4000);
      expect(edit.base['amount'], row.amount.toDouble());
      expect(edit.changes['categoryId'], 'cat-autre');
      expect(edit.base['categoryId'], row.categoryId);
    });

    test('note effacee : valeur null explicite', () {
      final row = cashExpenseRow(note: 'Urgence chantier');
      final draft = CashExpenseDraft(
        amount: row.amount,
        date: row.date,
        categoryId: row.categoryId,
        tierId: row.tierId,
        beneficiaryName: row.beneficiaryName,
      );

      final edit = CashExpenseEdit.diff(row, draft);

      expect(edit.changes.containsKey('note'), isTrue);
      expect(edit.changes['note'], isNull);
      expect(edit.base['note'], 'Urgence chantier');
    });
  });

  group('CashExpenseRef / CashTransferRef', () {
    test('ligne en attente : ref par clientId', () {
      final row = cashExpenseRow(isPending: true, clientId: 'c-1', id: 'c-1');

      expect(CashExpenseRef.of(row), const CashExpenseRef.client('c-1'));
    });

    test('ligne confirmee : ref par identifiant serveur', () {
      final row = cashExpenseRow(isPending: false, id: 'srv-1');

      expect(CashExpenseRef.of(row), const CashExpenseRef.server('srv-1'));
    });
  });
}
