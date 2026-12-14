import 'package:chantier_mobile/database/app_database.dart';
import 'package:chantier_mobile/database/converters/date_only_text.dart';
import 'package:chantier_mobile/database/tables/attendances.dart';
import 'package:drift/drift.dart';

part 'attendances_dao.g.dart';

/// Pointage recu du serveur (ADR 0027).
@DriftAccessor(tables: [Attendances])
class AttendancesDao extends DatabaseAccessor<AppDatabase>
    with _$AttendancesDaoMixin {
  AttendancesDao(super.attachedDatabase);

  /// Saisies d'une periode, bornes comprises (le texte `yyyy-MM-dd` se compare comme la date).
  Future<List<AttendanceEntryRow>> between(DateTime from, DateTime to) =>
      (select(attendances)..where(
            (t) => t.date.isBetweenValues(
              DateOnlyTextConverter.format(from),
              DateOnlyTextConverter.format(to),
            ),
          ))
          .get();

  Future<AttendanceEntryRow?> find(String tierId, DateTime date) =>
      (select(attendances)..where(
            (t) =>
                t.tierId.equals(tierId) &
                t.date.equals(DateOnlyTextConverter.format(date)),
          ))
          .getSingleOrNull();

  /// Ecrite seulement si la version recue est plus recente. Une saisie retiree puis refaite au
  /// serveur change d'identifiant : l'ancienne ligne de la meme personne et date est remplacee.
  Future<bool> upsertIfNewer(
    AttendanceEntryRow row, {
    bool overwrite = false,
  }) => transaction(() async {
    final existing = await find(row.tierId, row.date);
    if (existing != null) {
      if (existing.version > row.version) return false;
      if (existing.version == row.version && !overwrite) return false;
      if (existing.id != row.id) await deleteById(existing.id);
    }
    await into(attendances).insertOnConflictUpdate(row);
    return true;
  });

  /// Pierre tombale `deleted: attendance`.
  Future<int> deleteById(String id) =>
      (delete(attendances)..where((t) => t.id.equals(id))).go();

  Future<int> deleteByKey(String tierId, DateTime date) =>
      (delete(attendances)..where(
            (t) =>
                t.tierId.equals(tierId) &
                t.date.equals(DateOnlyTextConverter.format(date)),
          ))
          .go();

  /// Sortie de la fenetre du telephone : le serveur ne renvoie plus ces dates.
  Future<int> deleteBefore(DateTime date) =>
      (delete(attendances)..where(
            (t) =>
                t.date.isSmallerThanValue(DateOnlyTextConverter.format(date)),
          ))
          .go();
}
