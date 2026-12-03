import 'package:chantier_mobile/database/app_database.dart';
import 'package:chantier_mobile/database/tables/cash_expenses.dart';
import 'package:drift/drift.dart';

part 'cash_expenses_dao.g.dart';

/// Depenses d'une caisse (ADR 0023, 0026), y compris celles creees hors ligne.
@DriftAccessor(tables: [CashExpenses])
class CashExpensesDao extends DatabaseAccessor<AppDatabase>
    with _$CashExpensesDaoMixin {
  CashExpensesDao(super.attachedDatabase);

  Stream<List<CashExpenseRow>> watchByBox(String cashBoxId) =>
      (select(cashExpenses)
            ..where((t) => t.cashBoxId.equals(cashBoxId))
            ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
          .watch();

  Stream<CashExpenseRow?> watchById(String id) =>
      (select(cashExpenses)..where((t) => t.id.equals(id))).watchSingleOrNull();

  Future<CashExpenseRow?> getById(String id) =>
      (select(cashExpenses)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<CashExpenseRow?> findByClientId(String cashBoxId, String clientId) =>
      (select(cashExpenses)..where(
            (t) => t.cashBoxId.equals(cashBoxId) & t.clientId.equals(clientId),
          ))
          .getSingleOrNull();

  /// Depense saisie **hors ligne** : `id = clientId`, `version = 0`, `isPending = true`.
  Future<void> insertPending(CashExpenseRow row) async {
    assert(row.isPending && row.version == 0 && row.clientId == row.id);
    await into(cashExpenses).insert(row);
  }

  /// Correction, annulation, renvoi ou changement de caisse **jamais encore envoyes** : la ligne
  /// en attente est reecrite (meme transaction que la modification de sa saisie dans la file
  /// d'envoi, ADR 0009).
  Future<void> replacePending(CashExpenseRow row) async {
    assert(row.isPending && row.version == 0 && row.clientId == row.id);
    await into(cashExpenses).insertOnConflictUpdate(row.toCompanion(false));
  }

  /// Comme `MaterialRequestsDao.upsertIfNewer`.
  Future<bool> upsertIfNewer(CashExpenseRow row, {bool overwrite = false}) =>
      transaction(() async {
        final existing = await getById(row.id);
        if (existing != null) {
          if (existing.version > row.version) return false;
          if (existing.version == row.version && !overwrite) return false;
          await into(
            cashExpenses,
          ).insertOnConflictUpdate(row.toCompanion(false));
          return true;
        }
        final clientId = row.clientId;
        if (clientId != null) {
          final local = await findByClientId(row.cashBoxId, clientId);
          if (local != null) await deleteExpense(local.id);
        }
        await into(cashExpenses).insert(row);
        return true;
      });

  /// « Mettre sur une autre caisse » applique localement (optimiste) : l'originale passe
  /// `Cancelled` et une nouvelle ligne naît sur la caisse cible, en une transaction.
  Future<void> applyMove({
    required String originalId,
    required CashExpenseRow original,
    required CashExpenseRow created,
  }) => transaction(() async {
    await into(
      cashExpenses,
    ).insertOnConflictUpdate(original.toCompanion(false));
    await into(cashExpenses).insertOnConflictUpdate(created.toCompanion(false));
  });

  Future<int> deleteExpense(String id) =>
      (delete(cashExpenses)..where((t) => t.id.equals(id))).go();

  /// Pierre tombale de la caisse (le titulaire n'a jamais de depense sur une caisse de la
  /// direction : appele seulement par coherence avec les autres DAO de caisse).
  Future<int> deleteByBox(String cashBoxId, {required bool keepPending}) {
    final query = delete(cashExpenses)
      ..where((t) => t.cashBoxId.equals(cashBoxId));
    if (keepPending) query.where((t) => t.isPending.equals(false));
    return query.go();
  }
}
