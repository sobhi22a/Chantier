import 'package:chantier_mobile/database/app_database.dart';
import 'package:chantier_mobile/database/tables/cash_transfers.dart';
import 'package:drift/drift.dart';

part 'cash_transfers_dao.g.dart';

/// Remises d'une caisse (ADR 0023, 0026), y compris celles creees hors ligne.
@DriftAccessor(tables: [CashTransfers])
class CashTransfersDao extends DatabaseAccessor<AppDatabase>
    with _$CashTransfersDaoMixin {
  CashTransfersDao(super.attachedDatabase);

  Stream<List<CashTransferRow>> watchByBox(String cashBoxId) =>
      (select(cashTransfers)
            ..where((t) => t.cashBoxId.equals(cashBoxId))
            ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
          .watch();

  /// Alimentations et restitutions a traiter (a confirmer, contestees).
  Stream<List<CashTransferRow>> watchPending(String cashBoxId) =>
      (select(cashTransfers)..where(
            (t) =>
                t.cashBoxId.equals(cashBoxId) &
                (t.status.equals('AwaitingConfirmation') |
                    t.status.equals('Disputed')),
          ))
          .watch();

  Stream<CashTransferRow?> watchById(String id) => (select(
    cashTransfers,
  )..where((t) => t.id.equals(id))).watchSingleOrNull();

  Future<CashTransferRow?> getById(String id) =>
      (select(cashTransfers)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<CashTransferRow?> findByClientId(String cashBoxId, String clientId) =>
      (select(cashTransfers)..where(
            (t) => t.cashBoxId.equals(cashBoxId) & t.clientId.equals(clientId),
          ))
          .getSingleOrNull();

  /// Remise creee **hors ligne** : `id = clientId`, `version = 0`, `isPending = true`.
  Future<void> insertPending(CashTransferRow row) async {
    assert(row.isPending && row.version == 0 && row.clientId == row.id);
    await into(cashTransfers).insert(row);
  }

  /// Comme `MaterialRequestsDao.upsertIfNewer`.
  Future<bool> upsertIfNewer(CashTransferRow row, {bool overwrite = false}) =>
      transaction(() async {
        final existing = await getById(row.id);
        if (existing != null) {
          if (existing.version > row.version) return false;
          if (existing.version == row.version && !overwrite) return false;
          await into(
            cashTransfers,
          ).insertOnConflictUpdate(row.toCompanion(false));
          return true;
        }
        final clientId = row.clientId;
        if (clientId != null) {
          final local = await findByClientId(row.cashBoxId, clientId);
          if (local != null) await deleteTransfer(local.id);
        }
        await into(cashTransfers).insert(row);
        return true;
      });

  Future<int> deleteTransfer(String id) =>
      (delete(cashTransfers)..where((t) => t.id.equals(id))).go();

  /// Pierre tombale de la caisse : ses remises **confirmees** disparaissent avec elle ; celles
  /// encore en attente d'envoi restent (contrat §7).
  Future<int> deleteByBox(String cashBoxId, {required bool keepPending}) {
    final query = delete(cashTransfers)
      ..where((t) => t.cashBoxId.equals(cashBoxId));
    if (keepPending) query.where((t) => t.isPending.equals(false));
    return query.go();
  }
}
