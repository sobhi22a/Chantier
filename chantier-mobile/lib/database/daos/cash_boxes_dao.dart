import 'package:chantier_mobile/database/app_database.dart';
import 'package:chantier_mobile/database/tables/cash_boxes.dart';
import 'package:drift/drift.dart';

part 'cash_boxes_dao.g.dart';

/// Caisses connues du telephone (ADR 0023, 0026) : forme complete pour le titulaire, reduite
/// (sans montant) pour la direction.
@DriftAccessor(tables: [CashBoxes])
class CashBoxesDao extends DatabaseAccessor<AppDatabase>
    with _$CashBoxesDaoMixin {
  CashBoxesDao(super.attachedDatabase);

  /// « Mes caisses » (titulaire) : les siennes, ouvertes d'abord puis par chantier.
  Stream<List<CashBoxRow>> watchByHolder(
    String holderUserId, {
    bool includeClosed = false,
  }) {
    final query = select(cashBoxes)
      ..where((t) => t.holderUserId.equals(holderUserId));
    if (!includeClosed) query.where((t) => t.status.equals('Open'));
    query.orderBy([
      (t) => OrderingTerm.asc(
        const CustomExpression<int>(
          "CASE status WHEN 'Open' THEN 0 ELSE 1 END",
        ),
      ),
      (t) => OrderingTerm.asc(t.siteCode),
    ]);
    return query.watch();
  }

  /// Caisses ouvertes (direction, forme reduite) : les plus recemment alimentees en tete.
  Stream<List<CashBoxRow>> watchOpen() =>
      (select(cashBoxes)
            ..where((t) => t.status.equals('Open'))
            ..orderBy([(t) => OrderingTerm.desc(t.siteCode)]))
          .watch();

  Stream<CashBoxRow?> watchById(String id) =>
      (select(cashBoxes)..where((t) => t.id.equals(id))).watchSingleOrNull();

  Future<CashBoxRow?> getById(String id) =>
      (select(cashBoxes)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<bool> upsertIfNewer(CashBoxRow row, {bool overwrite = false}) =>
      transaction(() async {
        final existing = await getById(row.id);
        if (existing != null) {
          if (existing.version > row.version) return false;
          if (existing.version == row.version && !overwrite) return false;
        }
        await into(cashBoxes).insertOnConflictUpdate(row.toCompanion(false));
        return true;
      });

  Future<int> deleteBox(String id) =>
      (delete(cashBoxes)..where((t) => t.id.equals(id))).go();
}
