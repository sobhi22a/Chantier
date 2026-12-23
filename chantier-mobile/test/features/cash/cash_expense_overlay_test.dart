import 'package:chantier_mobile/database/app_database.dart';
import 'package:chantier_mobile/database/tables/outbox_operations.dart';
import 'package:chantier_mobile/features/cash/domain/cash_expense_overlay.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fixtures.dart';

OutboxRow _op({
  required String payloadJson,
  String operation = 'transition',
  OutboxStatus status = OutboxStatus.pending,
}) => OutboxRow(
  id: 1,
  clientId: 't1',
  ownerUserId: 'u',
  entity: 'cashExpense',
  operation: operation,
  siteId: 'site-uv18',
  label: 'x',
  payloadJson: payloadJson,
  status: status,
  attempts: 0,
  createdAt: DateTime.utc(2026, 11, 25),
);

void main() {
  group('overlayCashExpense', () {
    test('cancel depuis Submitted : statut provisoire Cancelled', () {
      final row = cashExpenseRow(status: 'Submitted');
      final op = _op(
        payloadJson:
            '{"cashBoxId":"box-1","expenseId":"${row.id}","action":"cancel","reasonCode":"EntryError"}',
      );

      final shown = overlayCashExpense(row, [op]);

      expect(shown.row.status, 'Cancelled');
      expect(shown.isStatusProvisional, isTrue);
      expect(shown.stored.status, 'Submitted');
    });

    test(
      'resubmit depuis NeedsInfo seulement : aucun effet depuis Submitted',
      () {
        final row = cashExpenseRow(status: 'Submitted');
        final op = _op(
          payloadJson:
              '{"cashBoxId":"box-1","expenseId":"${row.id}","action":"resubmit","reply":"Facture jointe"}',
        );

        expect(overlayCashExpense(row, [op]).isStatusProvisional, isFalse);
      },
    );

    test('resubmit depuis NeedsInfo : Submitted avec la reponse', () {
      final row = cashExpenseRow(status: 'NeedsInfo');
      final op = _op(
        payloadJson:
            '{"cashBoxId":"box-1","expenseId":"${row.id}","action":"resubmit","reply":"Facture jointe"}',
      );

      final shown = overlayCashExpense(row, [op]);

      expect(shown.row.status, 'Submitted');
      expect(shown.row.holderReply, 'Facture jointe');
    });

    test(
      'move depuis Submitted : annulee ici, la nouvelle depense suit la confirmation',
      () {
        final row = cashExpenseRow(status: 'Submitted');
        final op = _op(
          payloadJson:
              '{"cashBoxId":"box-1","expenseId":"${row.id}","action":"move","targetCashBoxId":"box-2","newExpenseClientId":"c-2"}',
        );

        final shown = overlayCashExpense(row, [op]);

        expect(shown.row.status, 'Cancelled');
      },
    );

    test('correction (update) : montant et categorie provisoires', () {
      final row = cashExpenseRow(
        amount: '3500.00',
        categoryId: 'cat-materiaux',
      );
      final op = _op(
        operation: 'update',
        payloadJson:
            '{"cashBoxId":"box-1","expenseId":"${row.id}","changes":{"amount":4000,"categoryId":"cat-autre"},"base":{"amount":3500,"categoryId":"cat-materiaux"}}',
      );

      final shown = overlayCashExpense(row, [op]);

      expect(shown.row.amount.toString(), '4000');
      expect(shown.row.categoryId, 'cat-autre');
      expect(shown.hasPendingChanges, isTrue);
    });

    test('operation refusee ou en conflit : jamais appliquee, needsCheck', () {
      final row = cashExpenseRow(status: 'Submitted');
      final op = _op(
        payloadJson:
            '{"cashBoxId":"box-1","expenseId":"${row.id}","action":"cancel","reasonCode":"EntryError"}',
        status: OutboxStatus.rejected,
      );

      final shown = overlayCashExpense(row, [op]);

      expect(shown.row.status, 'Submitted');
      expect(shown.needsCheck, isTrue);
    });

    test('une operation visant une autre depense est ignoree', () {
      final row = cashExpenseRow(status: 'Submitted');
      final op = _op(
        payloadJson:
            '{"cashBoxId":"box-1","expenseId":"autre-depense","action":"cancel","reasonCode":"EntryError"}',
      );

      expect(overlayCashExpense(row, [op]).isStatusProvisional, isFalse);
    });
  });
}
