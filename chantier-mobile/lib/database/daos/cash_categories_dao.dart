import 'package:chantier_mobile/database/app_database.dart';
import 'package:chantier_mobile/database/tables/cash_categories.dart';
import 'package:drift/drift.dart';

part 'cash_categories_dao.g.dart';

/// Catalogue des categories de depense de caisse (ADR 0026).
@DriftAccessor(tables: [CashCategories])
class CashCategoriesDao extends DatabaseAccessor<AppDatabase>
    with _$CashCategoriesDaoMixin {
  CashCategoriesDao(super.attachedDatabase);

  Stream<List<CashCategoryRow>> watchAll({bool includeInactive = false}) {
    final query = select(cashCategories)
      ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]);
    if (!includeInactive) query.where((t) => t.isActive.equals(true));
    return query.watch();
  }

  Future<CashCategoryRow?> getById(String id) =>
      (select(cashCategories)..where((t) => t.id.equals(id))).getSingleOrNull();

  /// Comme `MaterialRequestsDao.upsertIfNewer` : version plus recente seulement.
  Future<bool> upsertIfNewer(CashCategoryRow row, {bool overwrite = false}) =>
      transaction(() async {
        final existing = await getById(row.id);
        if (existing != null) {
          if (existing.version > row.version) return false;
          if (existing.version == row.version && !overwrite) return false;
        }
        await into(
          cashCategories,
        ).insertOnConflictUpdate(row.toCompanion(false));
        return true;
      });
}
