import 'package:chantier_mobile/database/app_database.dart';
import 'package:chantier_mobile/database/daos/delivery_photos_dao.dart'
    show PhotoFileErrors;
import 'package:chantier_mobile/database/tables/cash_photos.dart';
import 'package:chantier_mobile/database/tables/pending_cash_photo_files.dart';
import 'package:drift/drift.dart';

part 'cash_photos_dao.g.dart';

/// Metadonnees des justificatifs de depense et fichiers en attente d'envoi (ADR 0025, 0026),
/// sur le modele de `DeliveryPhotosDao`. Les **octets** ne sont jamais en base.
@DriftAccessor(tables: [CashPhotos, PendingCashPhotoFiles])
class CashPhotosDao extends DatabaseAccessor<AppDatabase>
    with _$CashPhotosDaoMixin {
  CashPhotosDao(super.attachedDatabase);

  Stream<List<CashPhotoRow>> watchByExpense(String expenseId) =>
      (select(cashPhotos)
            ..where((t) => t.expenseId.equals(expenseId))
            ..orderBy([(t) => OrderingTerm.asc(t.takenAt)]))
          .watch();

  Future<CashPhotoRow?> getById(String id) =>
      (select(cashPhotos)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<CashPhotoRow?> findByClientId(String expenseId, String clientId) =>
      (select(cashPhotos)..where(
            (t) => t.expenseId.equals(expenseId) & t.clientId.equals(clientId),
          ))
          .getSingleOrNull();

  Future<int> countByExpense(String expenseId) async {
    final count = cashPhotos.id.count();
    final query = selectOnly(cashPhotos)
      ..addColumns([count])
      ..where(cashPhotos.expenseId.equals(expenseId));
    return (await query.getSingle()).read(count) ?? 0;
  }

  /// Photo annoncee **hors ligne** : `id = clientId`, `version = 0`, `isPending = true`.
  Future<void> insertPending(CashPhotoRow row) async {
    assert(row.isPending && row.version == 0 && row.clientId == row.id);
    await into(cashPhotos).insert(row);
  }

  Future<bool> upsertIfNewer(CashPhotoRow row, {bool overwrite = false}) =>
      transaction(() async {
        final existing = await getById(row.id);
        if (existing != null) {
          if (existing.version > row.version) return false;
          if (existing.version == row.version && !overwrite) return false;
          await into(cashPhotos).insertOnConflictUpdate(row.toCompanion(false));
          return true;
        }
        final clientId = row.clientId;
        if (clientId != null) {
          final local = await findByClientId(row.expenseId, clientId);
          if (local != null) await deletePhoto(local.id);
        }
        await into(cashPhotos).insert(row);
        return true;
      });

  Future<int> deletePhoto(String id) =>
      (delete(cashPhotos)..where((t) => t.id.equals(id))).go();

  Future<int> deleteByBox(String cashBoxId, {required bool keepPending}) {
    final query = delete(cashPhotos)
      ..where((t) => t.cashBoxId.equals(cashBoxId));
    if (keepPending) query.where((t) => t.isPending.equals(false));
    return query.go();
  }

  // --- Fichiers en attente d'envoi ----------------------------------------------------------

  Future<bool> enqueueFile(PendingCashPhotoFilesCompanion file) =>
      transaction(() async {
        final existing = await getFile(file.clientId.value);
        if (existing != null) return false;
        await into(pendingCashPhotoFiles).insert(file);
        return true;
      });

  Future<PendingCashPhotoFileRow?> getFile(String clientId) => (select(
    pendingCashPhotoFiles,
  )..where((t) => t.clientId.equals(clientId))).getSingleOrNull();

  Future<List<({PendingCashPhotoFileRow file, CashPhotoRow photo})>>
  readyFilesFor(String ownerUserId, {int limit = 20}) async {
    final query =
        select(pendingCashPhotoFiles).join([
            innerJoin(
              cashPhotos,
              cashPhotos.clientId.equalsExp(pendingCashPhotoFiles.clientId) &
                  cashPhotos.expenseId.equalsExp(
                    pendingCashPhotoFiles.expenseId,
                  ) &
                  cashPhotos.isPending.equals(false),
            ),
          ])
          ..where(
            pendingCashPhotoFiles.ownerUserId.equals(ownerUserId) &
                (pendingCashPhotoFiles.lastErrorCode.isNull() |
                    pendingCashPhotoFiles.lastErrorCode.isNotIn(
                      PhotoFileErrors.permanent,
                    )),
          )
          ..orderBy([OrderingTerm.asc(pendingCashPhotoFiles.createdAt)])
          ..limit(limit);
    return [
      for (final row in await query.get())
        (
          file: row.readTable(pendingCashPhotoFiles),
          photo: row.readTable(cashPhotos),
        ),
    ];
  }

  Stream<List<PendingCashPhotoFileRow>> watchFiles(String ownerUserId) =>
      (select(pendingCashPhotoFiles)
            ..where((t) => t.ownerUserId.equals(ownerUserId))
            ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
          .watch();

  Future<Set<String>> knownRelativePaths(String ownerUserId) async {
    final rows = await (select(
      pendingCashPhotoFiles,
    )..where((t) => t.ownerUserId.equals(ownerUserId))).get();
    return {for (final row in rows) row.relativePath};
  }

  Stream<int> watchFileCount(String ownerUserId) {
    final count = pendingCashPhotoFiles.clientId.count();
    final query = selectOnly(pendingCashPhotoFiles)
      ..addColumns([count])
      ..where(pendingCashPhotoFiles.ownerUserId.equals(ownerUserId));
    return query.watchSingle().map((row) => row.read(count) ?? 0);
  }

  Future<void> markFileAttempt(String clientId, {String? errorCode}) =>
      (update(
        pendingCashPhotoFiles,
      )..where((t) => t.clientId.equals(clientId))).write(
        PendingCashPhotoFilesCompanion.custom(
          attempts: pendingCashPhotoFiles.attempts + const Constant(1),
          lastErrorCode: Variable<String>(errorCode),
        ),
      );

  Future<int> deleteFile(String clientId) => (delete(
    pendingCashPhotoFiles,
  )..where((t) => t.clientId.equals(clientId))).go();
}
