import 'dart:convert';

import 'package:chantier_mobile/core/sync/outbox_repository.dart';
import 'package:chantier_mobile/core/utils/stream_combine.dart';
import 'package:chantier_mobile/database/app_database.dart';
import 'package:chantier_mobile/database/tables/outbox_operations.dart';
import 'package:chantier_mobile/features/cash/data/cash_sync_decoder.dart';
import 'package:chantier_mobile/features/cash/domain/cash_expense_overlay.dart';
import 'package:chantier_mobile/features/cash/domain/cash_operations.dart';
import 'package:chantier_mobile/features/cash/domain/cash_settings.dart';
import 'package:chantier_mobile/features/cash/domain/cash_transfer_overlay.dart';
import 'package:chantier_mobile/features/materials/data/materials_repository.dart'
    show QueueResult;
import 'package:chantier_mobile/features/materials/data/photo_files.dart';
import 'package:chantier_mobile/features/sites/data/sync_decoder.dart';
import 'package:decimal/decimal.dart';
import 'package:drift/drift.dart' show Value;

/// Resultat de l'enregistrement d'une depense ou d'une restitution saisie hors ligne.
sealed class CashSaveResult {
  const CashSaveResult();
}

/// Enregistree sur le telephone, en attente d'envoi.
final class CashSaved extends CashSaveResult {
  const CashSaved(this.id);

  final String id;
}

/// La meme saisie a deja ete enregistree (double appui) : rien n'est ecrit une seconde fois.
final class CashAlreadySaved extends CashSaveResult {
  const CashAlreadySaved();
}

/// Aucune valeur n'a change : aucune operation n'est ajoutee.
final class CashUnchanged extends CashSaveResult {
  const CashUnchanged();
}

/// La saisie est en cours d'envoi : elle ne peut plus etre corrigee ici (reessayer apres l'envoi).
final class CashBusy extends CashSaveResult {
  const CashBusy();
}

/// Plus de justificatifs que la limite du serveur (5 par depense) : aucun n'est enregistre.
final class CashTooManyPhotos extends CashSaveResult {
  const CashTooManyPhotos();
}

/// Caisse d'un chef de chantier, depenses, restitutions, personnes et categories : **lecture dans
/// la base locale**, ecriture locale + operation d'envoi dans UNE transaction (ADR 0009, 0011),
/// jamais le reseau. Cote **titulaire** seulement (ADR 0023) : la direction agit depuis le web.
class CashRepository {
  CashRepository({
    required AppDatabase database,
    required OutboxRepository outbox,
    DateTime Function()? now,
    this.onLocalWrite,
    this.listThrottle = Duration.zero,
  }) : _db = database,
       _outbox = outbox,
       _now = now ?? DateTime.now;

  final AppDatabase _db;
  final OutboxRepository _outbox;
  final DateTime Function() _now;

  /// Appele apres un enregistrement : declenche l'envoi 2 s plus tard (`SyncScheduler`).
  final void Function()? onLocalWrite;

  /// Fenetre de regroupement des emissions de liste (R2-07).
  final Duration listThrottle;

  // --- Lecture ---------------------------------------------------------------------------------

  /// « Mes caisses » (titulaire), ouvertes d'abord.
  Stream<List<CashBoxRow>> watchBoxes(
    String holderUserId, {
    bool includeClosed = false,
  }) => _db.cashBoxesDao.watchByHolder(
    holderUserId,
    includeClosed: includeClosed,
  );

  Stream<CashBoxRow?> watchBox(String id) => _db.cashBoxesDao.watchById(id);

  Future<CashBoxRow?> getBox(String id) => _db.cashBoxesDao.getById(id);

  /// Depenses d'une caisse avec leurs saisies en attente (surcouche provisoire), les plus
  /// recentes en premier.
  Stream<List<CashExpenseView>> watchExpenses(
    String cashBoxId,
    String userId,
  ) => throttleLatest(
    combineLatestAll<List<CashExpenseView>>(
      [_db.cashExpensesDao.watchByBox(cashBoxId), _outbox.watch(userId)],
      (values) {
        final rows = values[0]! as List<CashExpenseRow>;
        final operations = [
          for (final op in values[1]! as List<OutboxRow>)
            if (op.isCashExpenseOperation) op,
        ];
        return [for (final row in rows) overlayCashExpense(row, operations)];
      },
    ),
    listThrottle,
  );

  /// Une depense avec ses saisies en attente ; `null` si elle n'existe plus sur le telephone.
  Stream<CashExpenseView?> watchExpense(String id, String userId) =>
      combineLatestAll<CashExpenseView?>(
        [_db.cashExpensesDao.watchById(id), _outbox.watch(userId)],
        (values) {
          final row = values[0] as CashExpenseRow?;
          if (row == null) return null;
          final operations = [
            for (final op in values[1]! as List<OutboxRow>)
              if (op.isCashExpenseOperation) op,
          ];
          return overlayCashExpense(row, operations);
        },
      );

  /// Restitutions et alimentations d'une caisse avec leurs saisies en attente (confirmation,
  /// contestation, annulation d'une restitution), les plus recentes en premier.
  Stream<List<CashTransferView>> watchTransfers(
    String cashBoxId,
    String userId,
  ) => throttleLatest(
    combineLatestAll<List<CashTransferView>>(
      [_db.cashTransfersDao.watchByBox(cashBoxId), _outbox.watch(userId)],
      (values) {
        final rows = values[0]! as List<CashTransferRow>;
        final operations = [
          for (final op in values[1]! as List<OutboxRow>)
            if (op.isCashTransferOperation) op,
        ];
        return [for (final row in rows) overlayCashTransfer(row, operations)];
      },
    ),
    listThrottle,
  );

  /// Une remise avec ses saisies en attente ; `null` si elle n'existe plus sur le telephone.
  Stream<CashTransferView?> watchTransfer(String id, String userId) =>
      combineLatestAll<CashTransferView?>(
        [_db.cashTransfersDao.watchById(id), _outbox.watch(userId)],
        (values) {
          final row = values[0] as CashTransferRow?;
          if (row == null) return null;
          final operations = [
            for (final op in values[1]! as List<OutboxRow>)
              if (op.isCashTransferOperation) op,
          ];
          return overlayCashTransfer(row, operations);
        },
      );

  Future<CashCategoryRow?> getCategory(String id) =>
      _db.cashCategoriesDao.getById(id);

  Stream<List<CashCategoryRow>> watchCategories() =>
      _db.cashCategoriesDao.watchAll();

  /// Toutes les categories, desactivees comprises (ecran de gestion).
  Stream<List<CashCategoryRow>> watchAllCategories() =>
      _db.cashCategoriesDao.watchAll(includeInactive: true);

  /// Reprend une categorie renvoyee par le serveur apres une gestion en ligne, sans attendre la
  /// synchronisation (qui rapporte la meme version).
  Future<void> applyServerCategory(CashCategoryRow row) =>
      _db.cashCategoriesDao.upsertIfNewer(row, overwrite: true);

  /// Personnes affectees au chantier (choix du beneficiaire, categorie « avec personne »).
  Stream<List<SitePersonRow>> watchSitePeople(String siteId) =>
      _db.sitePeopleDao.watchBySite(siteId);

  /// Justificatifs d'une depense (envoyes ou en attente), dans l'ordre de prise.
  Stream<List<CashPhotoRow>> watchPhotos(String expenseId) =>
      _db.cashPhotosDao.watchByExpense(expenseId);

  /// Fichiers de justificatifs en attente d'envoi du proprietaire.
  Stream<List<PendingCashPhotoFileRow>> watchPendingPhotoFiles(
    String ownerUserId,
  ) => _db.cashPhotosDao.watchFiles(ownerUserId);

  /// Nombre de justificatifs deja pris pour une depense (envoyes ou en attente).
  Future<int> photoCount(String expenseId) =>
      _db.cashPhotosDao.countByExpense(expenseId);

  /// Reglages de la caisse (derniere copie), ou valeurs par defaut avant la premiere
  /// synchronisation.
  Stream<CashSettings> watchSettings() => _db.appSettingsDao
      .watch(CashSettings.storageKey)
      .map(CashSettings.fromStorage);

  Future<CashSettings> settings() async => CashSettings.fromStorage(
    await _db.appSettingsDao.get(CashSettings.storageKey),
  );

  /// Reglages recus de `GET /settings/cash` : derniere copie gardee pour le hors ligne.
  Future<void> saveSettings(CashSettings settings) =>
      _db.appSettingsDao.set(CashSettings.storageKey, settings.toStorage());

  /// Ligne locale de la depense visee par une saisie de la file d'envoi (identifiant serveur ou
  /// `clientId`) ; `null` si elle a disparu du telephone.
  Future<CashExpenseRow?> expenseFor(OutboxRow operation) async {
    final ref = operation.cashExpenseRef ?? operation.cashPhotoExpenseRef;
    if (ref == null) return null;
    final id = ref.expenseId;
    if (id != null) return _db.cashExpensesDao.getById(id);
    final cashBoxId = operation.cashBoxId;
    final clientId = ref.expenseClientId;
    if (cashBoxId == null || clientId == null) return null;
    return _db.cashExpensesDao.findByClientId(cashBoxId, clientId);
  }

  /// Ligne locale de la remise visee par une saisie de la file d'envoi.
  Future<CashTransferRow?> transferFor(OutboxRow operation) async {
    final ref = operation.cashTransferRef;
    if (ref == null) return null;
    final id = ref.transferId;
    if (id != null) return _db.cashTransfersDao.getById(id);
    final cashBoxId = operation.cashBoxId;
    final clientId = ref.transferClientId;
    if (cashBoxId == null || clientId == null) return null;
    return _db.cashTransfersDao.findByClientId(cashBoxId, clientId);
  }

  // --- Depenses : creation et correction --------------------------------------------------------

  /// Enregistre une nouvelle depense ou avance : ligne locale « numero en attente », operation
  /// `cashExpense` / `create` et, pour chaque justificatif, ses metadonnees (`cashPhoto` /
  /// `create`), sa ligne locale et son fichier a envoyer, **dans la meme transaction**.
  Future<CashSaveResult> createExpense({
    required String clientId,
    required String cashBoxId,
    required String siteId,
    required String userId,
    required String holderName,
    required CashExpenseDraft draft,
    required String label,
    required String photoLabel,
    required int maxPhotos,
    List<CapturedPhoto> photos = const [],
    OutboxRow? replacing,
  }) async {
    if (photos.length > maxPhotos) return const CashTooManyPhotos();
    final now = _now().toUtc();
    final row = CashExpenseRow(
      id: clientId,
      clientId: clientId,
      clientCreatedAt: now,
      cashBoxId: cashBoxId,
      siteId: siteId,
      siteCode: siteId,
      holderUserId: userId,
      holderName: holderName,
      number: null,
      amount: draft.amount,
      date: draft.date,
      categoryId: draft.categoryId,
      categoryNameFr: '',
      categoryNameAr: null,
      tierId: draft.tierId,
      beneficiaryName: draft.beneficiaryName,
      note: draft.note,
      noProofReasonCode: draft.withPhoto ? null : draft.noProofReasonCode,
      status: 'Submitted',
      photoCount: 0,
      pendingPhotoCount: photos.length,
      marks: const [],
      version: 0,
      isPending: true,
      createdAt: now,
      createdByName: holderName,
    );

    final operations = <OutboxOperationsCompanion>[
      OutboxOperationsCompanion.insert(
        clientId: clientId,
        ownerUserId: userId,
        entity: CashExpenseEntity.name,
        operation: CashExpenseEntity.create,
        siteId: Value(siteId),
        label: label,
        payloadJson: jsonEncode(
          CashExpensePayloads.create(
            cashBoxId: cashBoxId,
            draft: draft,
            now: now,
          ),
        ),
        createdAt: now,
      ),
      for (final photo in photos)
        _photoOperation(
          photo: photo,
          cashBoxId: cashBoxId,
          expense: CashExpenseRef.client(clientId),
          siteId: siteId,
          userId: userId,
          label: photoLabel,
          now: now,
        ),
    ];

    final saved = await _outbox.saveWithOperations(
      operations: operations,
      localWrite: () async {
        if (replacing != null) await _outbox.abandon(replacing);
        await _db.cashExpensesDao.insertPending(row);
        for (final photo in photos) {
          await _writePhoto(
            photo: photo,
            expenseId: clientId,
            cashBoxId: cashBoxId,
            siteId: siteId,
            userId: userId,
            now: now,
          );
        }
      },
    );
    if (!saved) return const CashAlreadySaved();
    onLocalWrite?.call();
    return CashSaved(clientId);
  }

  /// Ajoute des justificatifs a une depense **deja enregistree** (« completer plus tard »).
  Future<CashSaveResult> addPhotos({
    required CashExpenseView view,
    required String userId,
    required List<CapturedPhoto> photos,
    required String photoLabel,
    required int maxPhotos,
  }) async {
    if (photos.isEmpty) return const CashUnchanged();
    final existing = await _db.cashPhotosDao.countByExpense(view.stored.id);
    if (existing + photos.length > maxPhotos) return const CashTooManyPhotos();
    final now = _now().toUtc();
    final ref = CashExpenseRef.of(view.stored);
    final saved = await _outbox.saveWithOperations(
      operations: [
        for (final photo in photos)
          _photoOperation(
            photo: photo,
            cashBoxId: view.stored.cashBoxId,
            expense: ref,
            siteId: view.stored.siteId,
            userId: userId,
            label: photoLabel,
            now: now,
          ),
      ],
      localWrite: () async {
        for (final photo in photos) {
          await _writePhoto(
            photo: photo,
            expenseId: view.stored.id,
            cashBoxId: view.stored.cashBoxId,
            siteId: view.stored.siteId,
            userId: userId,
            now: now,
          );
        }
      },
    );
    if (!saved) return const CashAlreadySaved();
    onLocalWrite?.call();
    return CashSaved(view.stored.id);
  }

  /// Retire un justificatif refuse ou non encore envoye (motif obligatoire si c'est le dernier,
  /// controle par le serveur).
  Future<QueueResult> removePhoto({
    required CashPhotoRow photo,
    required String cashBoxId,
    required String userId,
    required String clientId,
    required String label,
  }) async {
    final now = _now().toUtc();
    final saved = await _outbox.saveWithOperation(
      operation: OutboxOperationsCompanion.insert(
        clientId: clientId,
        ownerUserId: userId,
        entity: CashPhotoEntity.name,
        operation: CashPhotoEntity.transition,
        siteId: Value(photo.siteId),
        label: label,
        payloadJson: jsonEncode(
          CashPhotoPayloads.remove(
            cashBoxId: cashBoxId,
            ref: CashPhotoRef.of(photo),
            now: now,
          ),
        ),
        createdAt: now,
      ),
      localWrite: () async {},
    );
    if (!saved) return QueueResult.alreadyQueued;
    onLocalWrite?.call();
    return QueueResult.queued;
  }

  OutboxOperationsCompanion _photoOperation({
    required CapturedPhoto photo,
    required String cashBoxId,
    required CashExpenseRef expense,
    required String siteId,
    required String userId,
    required String label,
    required DateTime now,
  }) => OutboxOperationsCompanion.insert(
    clientId: photo.clientId,
    ownerUserId: userId,
    entity: CashPhotoEntity.name,
    operation: CashPhotoEntity.create,
    siteId: Value(siteId),
    label: label,
    payloadJson: jsonEncode(
      CashPhotoPayloads.create(
        cashBoxId: cashBoxId,
        expense: expense,
        now: now,
        takenAt: photo.takenAt,
        contentType: 'image/jpeg',
        sizeBytes: photo.sizeBytes,
        sha256: photo.sha256,
      ),
    ),
    createdAt: now,
  );

  Future<void> _writePhoto({
    required CapturedPhoto photo,
    required String expenseId,
    required String cashBoxId,
    required String siteId,
    required String userId,
    required DateTime now,
  }) async {
    await _db.cashPhotosDao.insertPending(
      CashPhotoRow(
        id: photo.clientId,
        clientId: photo.clientId,
        expenseId: expenseId,
        cashBoxId: cashBoxId,
        siteId: siteId,
        takenAt: photo.takenAt,
        contentType: 'image/jpeg',
        sizeBytes: photo.sizeBytes,
        contentStatus: 'Pending',
        version: 0,
        isPending: true,
      ),
    );
    await _db.cashPhotosDao.enqueueFile(
      PendingCashPhotoFilesCompanion.insert(
        clientId: photo.clientId,
        ownerUserId: userId,
        siteId: siteId,
        expenseId: expenseId,
        cashBoxId: cashBoxId,
        relativePath: photo.relativePath,
        sha256: photo.sha256,
        sizeBytes: photo.sizeBytes,
        takenAt: photo.takenAt,
        createdAt: now,
      ),
    );
  }

  /// Corrige une depense (montant, date, categorie, beneficiaire, remarque, motif).
  ///
  /// * depense **jamais envoyee** : la saisie en attente est simplement modifiee ;
  /// * depense connue du serveur : une operation `cashExpense` / `update` est ajoutee, avec la
  ///   valeur de depart de chaque champ modifie (comparaison a trois valeurs, ADR 0011).
  Future<CashSaveResult> editExpense({
    required CashExpenseView view,
    required CashExpenseDraft draft,
    required String userId,
    required String clientId,
    required String label,
    OutboxRow? replacing,
  }) async {
    if (view.isNotYetSent) return _editPendingExpense(view, draft, label);

    final edit = CashExpenseEdit.diff(view.row, draft);
    if (edit.isEmpty) {
      if (replacing != null) await _outbox.abandon(replacing);
      return const CashUnchanged();
    }
    final now = _now().toUtc();
    final saved = await _outbox.saveWithOperation(
      operation: OutboxOperationsCompanion.insert(
        clientId: clientId,
        ownerUserId: userId,
        entity: CashExpenseEntity.name,
        operation: CashExpenseEntity.update,
        siteId: Value(view.stored.siteId),
        label: label,
        payloadJson: jsonEncode(
          CashExpensePayloads.update(
            cashBoxId: view.stored.cashBoxId,
            ref: CashExpenseRef.of(view.stored),
            now: now,
            changes: edit.changes,
            base: edit.base,
          ),
        ),
        baseVersion: Value(
          view.stored.version > 0 ? view.stored.version : null,
        ),
        createdAt: now,
      ),
      localWrite: () async {
        if (replacing != null) await _outbox.abandon(replacing);
      },
    );
    if (!saved) return const CashAlreadySaved();
    onLocalWrite?.call();
    return CashSaved(view.stored.id);
  }

  Future<CashSaveResult> _editPendingExpense(
    CashExpenseView view,
    CashExpenseDraft draft,
    String label,
  ) async {
    final row = view.stored;
    final createOperation = await _db.outboxDao.getByClientId(row.id);
    if (createOperation == null ||
        createOperation.status != OutboxStatus.pending) {
      return const CashBusy();
    }
    final next = row.copyWith(
      amount: draft.amount,
      date: draft.date,
      categoryId: draft.categoryId,
      tierId: Value(draft.tierId),
      beneficiaryName: Value(draft.beneficiaryName),
      note: Value(draft.note),
      noProofReasonCode: Value(
        draft.withPhoto ? null : draft.noProofReasonCode,
      ),
    );
    final replaced = await _db.transaction(() async {
      final done = await _db.outboxDao.replacePendingPayload(
        createOperation.id,
        payloadJson: jsonEncode(
          CashExpensePayloads.create(
            cashBoxId: row.cashBoxId,
            draft: draft,
            now:
                DateTime.tryParse(
                  '${createOperation.cashPayload['clientCreatedAt']}',
                ) ??
                _now(),
          ),
        ),
        label: label,
      );
      if (done) await _db.cashExpensesDao.replacePending(next);
      return done;
    });
    if (!replaced) return const CashBusy();
    onLocalWrite?.call();
    return CashSaved(next.id);
  }

  Future<QueueResult> cancelExpense({
    required CashExpenseView view,
    required String userId,
    required String clientId,
    required String label,
    required String reasonCode,
    String? reasonNote,
  }) => _expenseTransition(
    view: view,
    userId: userId,
    clientId: clientId,
    label: label,
    payload: CashExpensePayloads.cancel(
      cashBoxId: view.stored.cashBoxId,
      ref: CashExpenseRef.of(view.stored),
      now: _now().toUtc(),
      reasonCode: reasonCode,
      reasonNote: reasonNote,
    ),
  );

  Future<QueueResult> resubmitExpense({
    required CashExpenseView view,
    required String userId,
    required String clientId,
    required String label,
    required String reply,
  }) => _expenseTransition(
    view: view,
    userId: userId,
    clientId: clientId,
    label: label,
    payload: CashExpensePayloads.resubmit(
      cashBoxId: view.stored.cashBoxId,
      ref: CashExpenseRef.of(view.stored),
      now: _now().toUtc(),
      reply: reply,
    ),
  );

  /// « Mettre sur une autre caisse » : [newExpenseClientId] designe la nouvelle depense, creee
  /// par le serveur sur [targetCashBoxId] (jamais fabriquee ici, CA-011.6).
  Future<QueueResult> moveExpense({
    required CashExpenseView view,
    required String userId,
    required String clientId,
    required String label,
    required String targetCashBoxId,
    required String newExpenseClientId,
    String? tierId,
  }) => _expenseTransition(
    view: view,
    userId: userId,
    clientId: clientId,
    label: label,
    payload: CashExpensePayloads.move(
      cashBoxId: view.stored.cashBoxId,
      ref: CashExpenseRef.of(view.stored),
      now: _now().toUtc(),
      targetCashBoxId: targetCashBoxId,
      newExpenseClientId: newExpenseClientId,
      tierId: tierId,
    ),
  );

  Future<QueueResult> _expenseTransition({
    required CashExpenseView view,
    required String userId,
    required String clientId,
    required String label,
    required Map<String, Object?> payload,
  }) async {
    final action = payload['action'] as String;
    final queued = await _db.outboxDao.allFor(userId);
    final already = queued.any(
      (op) =>
          op.cashTransitionAction == action &&
          op.targetsExpense(view.stored) &&
          (op.status == OutboxStatus.pending ||
              op.status == OutboxStatus.sending),
    );
    if (already) return QueueResult.alreadyQueued;

    final now = _now().toUtc();
    final saved = await _outbox.saveWithOperation(
      operation: OutboxOperationsCompanion.insert(
        clientId: clientId,
        ownerUserId: userId,
        entity: CashExpenseEntity.name,
        operation: CashExpenseEntity.transition,
        siteId: Value(view.stored.siteId),
        label: label,
        payloadJson: jsonEncode(payload),
        baseVersion: Value(
          view.stored.version > 0 ? view.stored.version : null,
        ),
        createdAt: now,
      ),
      localWrite: () async {},
    );
    if (!saved) return QueueResult.alreadyQueued;
    onLocalWrite?.call();
    return QueueResult.queued;
  }

  // --- Restitutions et reponses aux alimentations -----------------------------------------------

  /// Enregistre une restitution (le titulaire rend de l'argent a la caisse).
  Future<CashSaveResult> createReturn({
    required String clientId,
    required String cashBoxId,
    required String siteId,
    required String userId,
    required Decimal amount,
    required DateTime date,
    required String paymentMode,
    required String label,
    String? reference,
    String? note,
    OutboxRow? replacing,
  }) async {
    final now = _now().toUtc();
    final row = CashTransferRow(
      id: clientId,
      clientId: clientId,
      clientCreatedAt: now,
      cashBoxId: cashBoxId,
      siteId: siteId,
      siteCode: siteId,
      kind: 'Return',
      number: null,
      amount: amount,
      date: date,
      paymentMode: paymentMode,
      reference: reference,
      note: note,
      status: 'AwaitingConfirmation',
      observedByDirection: false,
      marks: const [],
      version: 0,
      isPending: true,
      createdAt: now,
      createdByName: null,
    );
    final saved = await _outbox.saveWithOperation(
      operation: OutboxOperationsCompanion.insert(
        clientId: clientId,
        ownerUserId: userId,
        entity: CashTransferEntity.name,
        operation: CashTransferEntity.create,
        siteId: Value(siteId),
        label: label,
        payloadJson: jsonEncode(
          CashTransferPayloads.createReturn(
            cashBoxId: cashBoxId,
            amount: amount,
            date: date,
            paymentMode: paymentMode,
            now: now,
            reference: reference,
            note: note,
          ),
        ),
        createdAt: now,
      ),
      localWrite: () async {
        if (replacing != null) await _outbox.abandon(replacing);
        await _db.cashTransfersDao.insertPending(row);
      },
    );
    if (!saved) return const CashAlreadySaved();
    onLocalWrite?.call();
    return CashSaved(clientId);
  }

  Future<QueueResult> confirmFunding({
    required CashTransferView view,
    required String userId,
    required String clientId,
    required String label,
  }) => _transferTransition(
    view: view,
    userId: userId,
    clientId: clientId,
    label: label,
    payload: CashTransferPayloads.confirm(
      cashBoxId: view.stored.cashBoxId,
      ref: CashTransferRef.of(view.stored),
      now: _now().toUtc(),
    ),
  );

  Future<QueueResult> disputeFunding({
    required CashTransferView view,
    required String userId,
    required String clientId,
    required String label,
    required String reasonCode,
    String? reasonNote,
    Decimal? receivedAmount,
  }) => _transferTransition(
    view: view,
    userId: userId,
    clientId: clientId,
    label: label,
    payload: CashTransferPayloads.dispute(
      cashBoxId: view.stored.cashBoxId,
      ref: CashTransferRef.of(view.stored),
      now: _now().toUtc(),
      reasonCode: reasonCode,
      reasonNote: reasonNote,
      receivedAmount: receivedAmount,
    ),
  );

  /// Annule une restitution non encore confirmee ou contestee (motif libre obligatoire).
  Future<QueueResult> cancelReturn({
    required CashTransferView view,
    required String userId,
    required String clientId,
    required String label,
    required String reasonNote,
  }) => _transferTransition(
    view: view,
    userId: userId,
    clientId: clientId,
    label: label,
    payload: CashTransferPayloads.cancel(
      cashBoxId: view.stored.cashBoxId,
      ref: CashTransferRef.of(view.stored),
      now: _now().toUtc(),
      reasonNote: reasonNote,
    ),
  );

  Future<QueueResult> _transferTransition({
    required CashTransferView view,
    required String userId,
    required String clientId,
    required String label,
    required Map<String, Object?> payload,
  }) async {
    final action = payload['action'] as String;
    final queued = await _db.outboxDao.allFor(userId);
    final already = queued.any(
      (op) =>
          op.cashTransitionAction == action &&
          op.targetsTransfer(view.stored) &&
          (op.status == OutboxStatus.pending ||
              op.status == OutboxStatus.sending),
    );
    if (already) return QueueResult.alreadyQueued;

    final now = _now().toUtc();
    final saved = await _outbox.saveWithOperation(
      operation: OutboxOperationsCompanion.insert(
        clientId: clientId,
        ownerUserId: userId,
        entity: CashTransferEntity.name,
        operation: CashTransferEntity.transition,
        siteId: Value(view.stored.siteId),
        label: label,
        payloadJson: jsonEncode(payload),
        baseVersion: Value(
          view.stored.version > 0 ? view.stored.version : null,
        ),
        createdAt: now,
      ),
      localWrite: () async {},
    );
    if (!saved) return QueueResult.alreadyQueued;
    onLocalWrite?.call();
    return QueueResult.queued;
  }

  // --- Synchronisation --------------------------------------------------------------------------

  /// Resultat `applied` ou `duplicate` d'une operation `cashExpense` ou `cashTransfer` : la
  /// ressource touchee **et les caisses impactees** (le solde change a chaque operation, contrat
  /// §7) remplacent les lignes locales. Leve `SyncDecodeException` si la ressource est illisible.
  Future<void> applyPushedCashResource(Object? resource) async {
    final decoded = decodeCashSyncResource(resource);
    await _db.transaction(() async {
      if (decoded.expense != null) {
        await _db.cashExpensesDao.upsertIfNewer(decoded.expense!);
      }
      if (decoded.previousExpense != null) {
        await _db.cashExpensesDao.upsertIfNewer(
          decoded.previousExpense!,
          overwrite: true,
        );
      }
      if (decoded.transfer != null) {
        await _db.cashTransfersDao.upsertIfNewer(decoded.transfer!);
      }
      for (final box in decoded.cashBoxes) {
        await _db.cashBoxesDao.upsertIfNewer(box, overwrite: true);
      }
    });
  }

  /// Etat du serveur renvoye avec un `conflict` : les lignes locales le suivent (le serveur
  /// gagne). Une reponse illisible est ignoree ici : l'ecran « A verifier » garde ce qu'il peut
  /// afficher.
  Future<void> applyServerCashState(Object? current) async {
    if (current == null) return;
    try {
      await applyPushedCashResource(current);
    } on SyncDecodeException {
      return;
    }
  }

  /// Resultat `applied` ou `duplicate` d'une operation `cashPhoto` : les metadonnees du serveur
  /// remplacent la ligne locale. Le fichier part ensuite (`CashPhotoUploadService`).
  Future<void> applyPushedCashPhoto(Object? resource) async {
    await _db.cashPhotosDao.upsertIfNewer(decodeCashPhotoResource(resource));
  }
}
