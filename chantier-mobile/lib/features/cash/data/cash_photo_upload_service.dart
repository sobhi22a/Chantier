import 'dart:io';

import 'package:chantier_mobile/core/api/generated/export.dart'
    show CashPhotoResponse;
import 'package:chantier_mobile/core/network/api_exception.dart';
import 'package:chantier_mobile/core/utils/sha256.dart';
import 'package:chantier_mobile/database/app_database.dart';
import 'package:chantier_mobile/database/daos/delivery_photos_dao.dart'
    show PhotoFileErrors;
import 'package:chantier_mobile/features/cash/data/cash_photo_remote.dart';
import 'package:chantier_mobile/features/materials/data/photo_files.dart';
import 'package:chantier_mobile/features/sites/data/sync_decoder.dart';
import 'package:logging/logging.dart';

/// Envoi des **fichiers** des justificatifs de depense (ADR 0025), apres le push de leurs
/// metadonnees ; meme logique que `PhotoUploadService` (bons de livraison).
///
/// * un fichier a la fois, dans l'ordre de prise, par petits lots, jamais en parallele ;
/// * seuls les fichiers dont les metadonnees sont deja confirmees par le serveur partent ;
/// * le fichier est supprime **apres** la confirmation du serveur seulement.
class CashPhotoUploadService {
  CashPhotoUploadService({
    required AppDatabase database,
    required CashPhotoRemote remote,
    required PhotoFiles files,
    DateTime Function()? now,
    this.batchSize = 20,
  }) : _db = database,
       _remote = remote,
       _files = files,
       _now = now ?? DateTime.now;

  final AppDatabase _db;
  final CashPhotoRemote _remote;
  final PhotoFiles _files;
  final DateTime Function() _now;

  /// Rejeux immediats apres un `409 CONFLIT_VERSION` du `PUT` (R2-04).
  static const int retriesOnConflict = 2;

  final int batchSize;

  static final Logger _log = Logger('CashPhotoUpload');

  /// Envoie les fichiers prets de [ownerUserId] ; retourne le nombre de fichiers confirmes.
  Future<int> uploadPending(String ownerUserId) async {
    await _removeOrphans(ownerUserId);
    var uploaded = 0;
    while (true) {
      final ready = await _db.cashPhotosDao.readyFilesFor(
        ownerUserId,
        limit: batchSize,
      );
      if (ready.isEmpty) return uploaded;
      for (final item in ready) {
        if (await _uploadOne(ownerUserId, item.file, item.photo)) uploaded++;
      }
    }
  }

  Future<bool> _uploadOne(
    String ownerUserId,
    PendingCashPhotoFileRow pending,
    CashPhotoRow photo,
  ) async {
    final file = await _files.fileFor(ownerUserId, pending.relativePath);
    if (!await file.exists()) {
      await _fail(pending, 'INTROUVABLE');
      return false;
    }
    if (await Sha256.hexOfFile(file) != pending.sha256) {
      await _fail(pending, 'TYPE_FICHIER_REFUSE');
      return false;
    }

    try {
      final response = await _uploadWithRetry(pending, photo, file);
      final confirmed = CashPhotoRow(
        id: response.id,
        clientId: response.clientId ?? photo.clientId,
        expenseId: response.expenseId,
        cashBoxId: response.cashBoxId,
        siteId: response.siteId,
        takenAt: response.takenAt.toUtc(),
        contentType: response.contentType,
        sizeBytes: response.sizeBytes,
        contentStatus: response.contentStatus.json ?? 'Uploaded',
        version: _versionOf(response.version),
        isPending: false,
      );
      await _db.transaction(() async {
        await _db.cashPhotosDao.upsertIfNewer(confirmed, overwrite: true);
        await _db.cashPhotosDao.deleteFile(pending.clientId);
      });
      await _files.delete(ownerUserId, pending.relativePath);
      return true;
    } on ApiException catch (error) {
      final permanent = _permanentCode(error);
      if (permanent == null) {
        await _db.cashPhotosDao.markFileAttempt(
          pending.clientId,
          errorCode: error.code,
        );
        rethrow;
      }
      _log.warning('Justificatif refuse par le serveur ($permanent).');
      await _fail(pending, permanent);
      return false;
    }
  }

  Future<CashPhotoResponse> _uploadWithRetry(
    PendingCashPhotoFileRow pending,
    CashPhotoRow photo,
    File file,
  ) async {
    for (var attempt = 0; ; attempt++) {
      try {
        return await _remote.upload(photoId: photo.id, file: file);
      } on ConflictApiException catch (error) {
        if (error.code != 'CONFLIT_VERSION' || attempt >= retriesOnConflict) {
          rethrow;
        }
      }
    }
  }

  Future<void> _fail(PendingCashPhotoFileRow pending, String code) =>
      _db.cashPhotosDao.markFileAttempt(pending.clientId, errorCode: code);

  static String? _permanentCode(ApiException error) {
    final code = error.code;
    return switch (error.status) {
      400 => 'VALIDATION',
      404 => 'INTROUVABLE',
      409 when code == 'CONFLIT_VERSION' => null,
      409 => 'PHOTO_DEJA_ENVOYEE',
      413 => 'FICHIER_TROP_GROS',
      415 => 'TYPE_FICHIER_REFUSE',
      422 => PhotoFileErrors.isPermanent(code) ? code : 'TYPE_FICHIER_REFUSE',
      _ => null,
    };
  }

  static int _versionOf(String version) {
    final parsed = int.tryParse(version);
    if (parsed == null) throw const SyncDecodeException('cashPhoto');
    return parsed;
  }

  Future<void> _removeOrphans(String ownerUserId) async {
    final known = await _db.cashPhotosDao.knownRelativePaths(ownerUserId);
    final removed = await _files.removeOrphans(ownerUserId, known, now: _now());
    if (removed > 0) {
      _log.info('$removed fichier(s) de justificatif orphelin(s).');
    }
  }
}
