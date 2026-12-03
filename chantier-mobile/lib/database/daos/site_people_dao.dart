import 'package:chantier_mobile/database/app_database.dart';
import 'package:chantier_mobile/database/tables/site_people.dart';
import 'package:drift/drift.dart';

part 'site_people_dao.g.dart';

/// Personnes affectees aux chantiers du titulaire (ADR 0026) : choix de qui est paye.
@DriftAccessor(tables: [SitePeople])
class SitePeopleDao extends DatabaseAccessor<AppDatabase>
    with _$SitePeopleDaoMixin {
  SitePeopleDao(super.attachedDatabase);

  /// Personnes actives d'un chantier, par nom (ADR Collation : tri sensible aux accents arabes
  /// et francais comme le reste de l'application).
  Stream<List<SitePersonRow>> watchBySite(String siteId) =>
      (select(sitePeople)
            ..where((t) => t.siteId.equals(siteId) & t.isActive.equals(true))
            ..orderBy([(t) => OrderingTerm.asc(t.fullName)]))
          .watch();

  Future<SitePersonRow?> getById(String id) =>
      (select(sitePeople)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<SitePersonRow?> findByTier(String siteId, String tierId) =>
      (select(sitePeople)
            ..where((t) => t.siteId.equals(siteId) & t.tierId.equals(tierId)))
          .getSingleOrNull();

  Future<bool> upsertIfNewer(SitePersonRow row, {bool overwrite = false}) =>
      transaction(() async {
        final existing = await getById(row.id);
        if (existing != null) {
          if (existing.version > row.version) return false;
          if (existing.version == row.version && !overwrite) return false;
        }
        await into(sitePeople).insertOnConflictUpdate(row.toCompanion(false));
        return true;
      });

  Future<int> deletePerson(String id) =>
      (delete(sitePeople)..where((t) => t.id.equals(id))).go();

  Future<int> deleteBySite(String siteId) =>
      (delete(sitePeople)..where((t) => t.siteId.equals(siteId))).go();
}
