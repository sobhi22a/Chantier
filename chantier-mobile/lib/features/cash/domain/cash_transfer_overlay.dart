import 'package:chantier_mobile/database/app_database.dart';
import 'package:chantier_mobile/database/tables/outbox_operations.dart';
import 'package:chantier_mobile/features/cash/domain/cash_operations.dart';
import 'package:decimal/decimal.dart';
import 'package:drift/drift.dart' show Value;
import 'package:equatable/equatable.dart';

/// Une remise **telle que le titulaire doit la voir** : l'etat du serveur plus ses saisies en
/// attente d'envoi (confirmation, contestation d'une alimentation ; annulation d'une restitution
/// non encore traitee), meme principe que `CashExpenseView`.
class CashTransferView extends Equatable {
  const CashTransferView({
    required this.row,
    required this.stored,
    this.pendingOperations = const [],
    this.isStatusProvisional = false,
    this.needsCheck = false,
  });

  factory CashTransferView.plain(CashTransferRow row) =>
      CashTransferView(row: row, stored: row);

  final CashTransferRow row;
  final CashTransferRow stored;
  final List<OutboxRow> pendingOperations;
  final bool isStatusProvisional;
  final bool needsCheck;

  String get id => row.id;

  bool get isNotYetSent => row.isPending;

  bool get hasPendingOperation => pendingOperations.isNotEmpty || row.isPending;

  @override
  List<Object?> get props => [
    row,
    stored,
    pendingOperations,
    isStatusProvisional,
    needsCheck,
  ];
}

/// Memes regles de statut que le serveur (`CashTransfer`, ADR 0011) : `confirm` et `dispute`
/// depuis « a confirmer » seulement (alimentation) ; `cancel` depuis « a confirmer » ou
/// « contestee » seulement (restitution).
CashTransferView overlayCashTransfer(
  CashTransferRow stored,
  Iterable<OutboxRow> operations,
) {
  var row = stored;
  var provisionalStatus = false;
  var needsCheck = false;
  final pending = <OutboxRow>[];

  for (final op in operations) {
    if (!op.targetsTransfer(stored)) continue;
    if (op.status == OutboxStatus.conflict ||
        op.status == OutboxStatus.rejected) {
      needsCheck = true;
      continue;
    }
    if (op.operation == CashTransferEntity.create) continue;
    pending.add(op);

    if (op.operation == CashTransferEntity.transition) {
      final next = _applyTransition(row, op);
      if (next != null) {
        row = next;
        provisionalStatus = true;
      }
    }
  }

  return CashTransferView(
    row: row,
    stored: stored,
    pendingOperations: pending,
    isStatusProvisional: provisionalStatus,
    needsCheck: needsCheck,
  );
}

CashTransferRow? _applyTransition(CashTransferRow row, OutboxRow op) {
  final payload = op.cashPayload;
  switch (op.cashTransitionAction) {
    case CashTransferEntity.confirm:
      if (row.status != 'AwaitingConfirmation') return null;
      return row.copyWith(status: 'Confirmed');
    case CashTransferEntity.dispute:
      if (row.status != 'AwaitingConfirmation') return null;
      final receivedAmount = payload['receivedAmount'];
      return row.copyWith(
        status: 'Disputed',
        disputeReasonCode: Value(payload['reasonCode'] as String?),
        disputeNote: Value(payload['reasonNote'] as String?),
        disputeReceivedAmount: Value(
          receivedAmount == null
              ? null
              : Decimal.tryParse('$receivedAmount'),
        ),
      );
    case CashTransferEntity.cancel:
      if (row.status != 'AwaitingConfirmation' && row.status != 'Disputed') {
        return null;
      }
      return row.copyWith(
        status: 'Cancelled',
        cancelNote: Value(payload['reasonNote'] as String?),
      );
    default:
      return null;
  }
}
