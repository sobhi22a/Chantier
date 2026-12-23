import 'package:chantier_mobile/database/app_database.dart';
import 'package:chantier_mobile/database/tables/outbox_operations.dart';
import 'package:chantier_mobile/features/cash/domain/cash_transfer_overlay.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fixtures.dart';

OutboxRow _op({
  required String payloadJson,
  OutboxStatus status = OutboxStatus.pending,
}) => OutboxRow(
  id: 1,
  clientId: 't1',
  ownerUserId: 'u',
  entity: 'cashTransfer',
  operation: 'transition',
  siteId: 'site-uv18',
  label: 'x',
  payloadJson: payloadJson,
  status: status,
  attempts: 0,
  createdAt: DateTime.utc(2026, 11, 25),
);

void main() {
  group('overlayCashTransfer', () {
    test('confirm depuis AwaitingConfirmation : statut provisoire Confirmed', () {
      final row = cashTransferRow(
        kind: 'Funding',
        status: 'AwaitingConfirmation',
      );
      final op = _op(
        payloadJson:
            '{"cashBoxId":"box-1","transferId":"${row.id}","action":"confirm"}',
      );

      final shown = overlayCashTransfer(row, [op]);

      expect(shown.row.status, 'Confirmed');
      expect(shown.isStatusProvisional, isTrue);
      expect(shown.stored.status, 'AwaitingConfirmation');
    });

    test('confirm depuis Disputed : aucun effet', () {
      final row = cashTransferRow(kind: 'Funding', status: 'Disputed');
      final op = _op(
        payloadJson:
            '{"cashBoxId":"box-1","transferId":"${row.id}","action":"confirm"}',
      );

      expect(overlayCashTransfer(row, [op]).isStatusProvisional, isFalse);
    });

    test(
      'dispute depuis AwaitingConfirmation : statut provisoire Disputed avec le motif',
      () {
        final row = cashTransferRow(
          kind: 'Funding',
          status: 'AwaitingConfirmation',
        );
        final op = _op(
          payloadJson:
              '{"cashBoxId":"box-1","transferId":"${row.id}","action":"dispute","reasonCode":"AmountMismatch","reasonNote":"Montant recu different","receivedAmount":18000}',
        );

        final shown = overlayCashTransfer(row, [op]);

        expect(shown.row.status, 'Disputed');
        expect(shown.row.disputeReasonCode, 'AmountMismatch');
        expect(shown.row.disputeReceivedAmount?.toString(), '18000');
      },
    );

    test(
      'cancel (restitution) depuis AwaitingConfirmation : statut provisoire Cancelled',
      () {
        final row = cashTransferRow(
          kind: 'Restitution',
          status: 'AwaitingConfirmation',
        );
        final op = _op(
          payloadJson:
              '{"cashBoxId":"box-1","transferId":"${row.id}","action":"cancel","reasonNote":"Erreur de saisie"}',
        );

        final shown = overlayCashTransfer(row, [op]);

        expect(shown.row.status, 'Cancelled');
        expect(shown.row.cancelNote, 'Erreur de saisie');
      },
    );

    test('cancel (restitution) depuis Disputed : aussi autorise', () {
      final row = cashTransferRow(kind: 'Restitution', status: 'Disputed');
      final op = _op(
        payloadJson:
            '{"cashBoxId":"box-1","transferId":"${row.id}","action":"cancel","reasonNote":"Erreur"}',
      );

      expect(overlayCashTransfer(row, [op]).row.status, 'Cancelled');
    });

    test('cancel depuis Confirmed : aucun effet (deja definitif)', () {
      final row = cashTransferRow(kind: 'Restitution', status: 'Confirmed');
      final op = _op(
        payloadJson:
            '{"cashBoxId":"box-1","transferId":"${row.id}","action":"cancel","reasonNote":"Erreur"}',
      );

      expect(overlayCashTransfer(row, [op]).isStatusProvisional, isFalse);
    });

    test('operation refusee ou en conflit : jamais appliquee, needsCheck', () {
      final row = cashTransferRow(
        kind: 'Funding',
        status: 'AwaitingConfirmation',
      );
      final op = _op(
        payloadJson:
            '{"cashBoxId":"box-1","transferId":"${row.id}","action":"confirm"}',
        status: OutboxStatus.conflict,
      );

      final shown = overlayCashTransfer(row, [op]);

      expect(shown.row.status, 'AwaitingConfirmation');
      expect(shown.needsCheck, isTrue);
    });

    test('une operation visant une autre remise est ignoree', () {
      final row = cashTransferRow(
        kind: 'Funding',
        status: 'AwaitingConfirmation',
      );
      final op = _op(
        payloadJson:
            '{"cashBoxId":"box-1","transferId":"autre-remise","action":"confirm"}',
      );

      expect(overlayCashTransfer(row, [op]).isStatusProvisional, isFalse);
    });
  });
}
