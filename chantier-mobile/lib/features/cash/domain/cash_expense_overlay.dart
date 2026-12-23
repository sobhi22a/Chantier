import 'package:chantier_mobile/database/app_database.dart';
import 'package:chantier_mobile/database/tables/outbox_operations.dart';
import 'package:chantier_mobile/features/cash/domain/cash_operations.dart';
import 'package:decimal/decimal.dart';
import 'package:drift/drift.dart' show Value;
import 'package:equatable/equatable.dart';

/// Une depense **telle que le titulaire doit la voir** : l'etat du serveur (ligne locale) plus
/// ses saisies en attente d'envoi (surcouche provisoire, meme principe que `RequestView`).
///
/// * [row] : ligne a afficher (statut et champs modifies provisoires deja appliques) ;
/// * [isStatusProvisional] : le statut affiche vient d'une saisie en attente (« a confirmer ») ;
/// * [hasPendingChanges] : une correction attend son envoi ;
/// * [needsCheck] : une saisie de cette depense est refusee ou en conflit (« A verifier »).
class CashExpenseView extends Equatable {
  const CashExpenseView({
    required this.row,
    required this.stored,
    this.pendingOperations = const [],
    this.isStatusProvisional = false,
    this.hasPendingChanges = false,
    this.needsCheck = false,
  });

  factory CashExpenseView.plain(CashExpenseRow row) =>
      CashExpenseView(row: row, stored: row);

  final CashExpenseRow row;

  /// Ligne stockee, sans surcouche (valeurs de depart d'une modification).
  final CashExpenseRow stored;
  final List<OutboxRow> pendingOperations;
  final bool isStatusProvisional;
  final bool hasPendingChanges;
  final bool needsCheck;

  String get id => row.id;

  /// Creation jamais confirmee par le serveur : pas de numero, pas encore sur le serveur.
  bool get isNotYetSent => row.isPending;

  bool get hasPendingOperation => pendingOperations.isNotEmpty || row.isPending;

  @override
  List<Object?> get props => [
    row,
    stored,
    pendingOperations,
    isStatusProvisional,
    hasPendingChanges,
    needsCheck,
  ];
}

/// Applique les saisies en attente [operations] (dans l'ordre de creation) a la ligne [stored].
///
/// Fonction **pure**. Memes regles de statut que le serveur (`CashExpense`, ADR 0011) : `cancel`
/// depuis Saisie ou A completer seulement, `resubmit` depuis A completer seulement. `move` annule
/// la depense d'origine ici ; la nouvelle depense sur la caisse cible n'apparait qu'a la
/// confirmation du serveur (meme principe qu'une zone fusionnee, CA-011.6).
CashExpenseView overlayCashExpense(
  CashExpenseRow stored,
  Iterable<OutboxRow> operations,
) {
  var row = stored;
  var provisionalStatus = false;
  var pendingChanges = false;
  var needsCheck = false;
  final pending = <OutboxRow>[];

  for (final op in operations) {
    if (!op.targetsExpense(stored)) continue;
    if (op.status == OutboxStatus.conflict ||
        op.status == OutboxStatus.rejected) {
      needsCheck = true;
      continue;
    }
    if (op.operation == CashExpenseEntity.create) continue;
    pending.add(op);

    if (op.operation == CashExpenseEntity.update) {
      final changed = _applyChanges(row, op.cashPayload['changes']);
      if (changed != null) {
        row = changed;
        pendingChanges = true;
      }
    } else if (op.operation == CashExpenseEntity.transition) {
      final next = _applyTransition(row, op);
      if (next != null) {
        row = next;
        provisionalStatus = true;
      }
    }
  }

  return CashExpenseView(
    row: row,
    stored: stored,
    pendingOperations: pending,
    isStatusProvisional: provisionalStatus,
    hasPendingChanges: pendingChanges,
    needsCheck: needsCheck,
  );
}

CashExpenseRow? _applyChanges(CashExpenseRow row, Object? raw) {
  if (raw is! Map) return null;
  final changes = Map<String, Object?>.from(raw);
  var next = row;
  var touched = false;

  final amount = changes[CashExpenseFieldNames.amount];
  if (amount != null) {
    final value = Decimal.tryParse('$amount');
    if (value != null) {
      next = next.copyWith(amount: value);
      touched = true;
    }
  }
  final date = changes[CashExpenseFieldNames.date];
  if (date is String) {
    final parsed = DateTime.tryParse(date);
    if (parsed != null) {
      next = next.copyWith(
        date: DateTime.utc(parsed.year, parsed.month, parsed.day),
      );
      touched = true;
    }
  }
  final categoryId = changes[CashExpenseFieldNames.categoryId];
  if (categoryId is String) {
    next = next.copyWith(categoryId: categoryId);
    touched = true;
  }
  if (changes.containsKey(CashExpenseFieldNames.tierId)) {
    next = next.copyWith(
      tierId: _nullableText(changes[CashExpenseFieldNames.tierId]),
    );
    touched = true;
  }
  if (changes.containsKey(CashExpenseFieldNames.beneficiaryName)) {
    next = next.copyWith(
      beneficiaryName: _nullableText(
        changes[CashExpenseFieldNames.beneficiaryName],
      ),
    );
    touched = true;
  }
  if (changes.containsKey(CashExpenseFieldNames.note)) {
    next = next.copyWith(
      note: _nullableText(changes[CashExpenseFieldNames.note]),
    );
    touched = true;
  }
  if (changes.containsKey(CashExpenseFieldNames.noProofReasonCode)) {
    next = next.copyWith(
      noProofReasonCode: _nullableText(
        changes[CashExpenseFieldNames.noProofReasonCode],
      ),
    );
    touched = true;
  }
  return touched ? next : null;
}

/// `null` du JSON = champ efface ; `copyWith` de Drift veut un `Value`.
Value<String?> _nullableText(Object? raw) => Value(raw is String ? raw : null);

CashExpenseRow? _applyTransition(CashExpenseRow row, OutboxRow op) {
  switch (op.cashTransitionAction) {
    case CashExpenseEntity.cancel:
      if (row.status != 'Submitted' && row.status != 'NeedsInfo') return null;
      final payload = op.cashPayload;
      return row.copyWith(
        status: 'Cancelled',
        cancelReasonCode: Value(payload['reasonCode'] as String?),
        cancelNote: Value(payload['reasonNote'] as String?),
      );
    case CashExpenseEntity.resubmit:
      if (row.status != 'NeedsInfo') return null;
      return row.copyWith(
        status: 'Submitted',
        holderReply: Value(op.cashPayload['reply'] as String?),
      );
    case CashExpenseEntity.move:
      // La depense d'origine est annulee tout de suite ; la nouvelle depense (caisse cible)
      // n'est connue qu'a la confirmation du serveur.
      if (row.status != 'Submitted' && row.status != 'NeedsInfo') return null;
      return row.copyWith(status: 'Cancelled');
    default:
      return null;
  }
}
