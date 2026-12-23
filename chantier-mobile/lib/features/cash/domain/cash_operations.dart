import 'dart:convert';

import 'package:chantier_mobile/database/app_database.dart';
import 'package:chantier_mobile/database/converters/date_only_text.dart';
import 'package:decimal/decimal.dart';
import 'package:equatable/equatable.dart';

/// Entites et operations de la file d'envoi pour la caisse d'un chef de chantier (ADR 0023,
/// 0025, 0026). Le mobile n'agit que pour le **titulaire** : depenses, restitutions, reponses aux
/// alimentations et justificatifs (la direction ouvre, alimente et controle depuis le web).
abstract final class CashExpenseEntity {
  static const String name = 'cashExpense';
  static const String create = 'create';
  static const String update = 'update';
  static const String transition = 'transition';

  static const String cancel = 'cancel';
  static const String resubmit = 'resubmit';
  static const String move = 'move';
}

abstract final class CashTransferEntity {
  static const String name = 'cashTransfer';
  static const String create = 'create';
  static const String transition = 'transition';

  static const String confirm = 'confirm';
  static const String dispute = 'dispute';
  static const String cancel = 'cancel';
}

abstract final class CashPhotoEntity {
  static const String name = 'cashPhoto';
  static const String create = 'create';
  static const String transition = 'transition';

  static const String remove = 'remove';
}

/// Champs d'une depense que le telephone peut corriger (`changes` d'un `update`, ADR 0011).
abstract final class CashExpenseFieldNames {
  static const String amount = 'amount';
  static const String date = 'date';
  static const String categoryId = 'categoryId';
  static const String tierId = 'tierId';
  static const String beneficiaryName = 'beneficiaryName';
  static const String note = 'note';
  static const String noProofReasonCode = 'noProofReasonCode';

  /// Ordre d'affichage dans « A verifier ».
  static const List<String> editable = [
    amount,
    date,
    categoryId,
    tierId,
    beneficiaryName,
    note,
    noProofReasonCode,
  ];
}

/// Depense visee par une operation : son identifiant serveur, ou le `clientId` de sa creation
/// tant que le serveur n'a pas repondu (meme convention que `RequestRef`).
class CashExpenseRef extends Equatable {
  const CashExpenseRef.server(String this.expenseId) : expenseClientId = null;

  const CashExpenseRef.client(String this.expenseClientId) : expenseId = null;

  factory CashExpenseRef.of(CashExpenseRow row) => row.isPending
      ? CashExpenseRef.client(row.clientId ?? row.id)
      : CashExpenseRef.server(row.id);

  final String? expenseId;
  final String? expenseClientId;

  Map<String, Object?> toJson() => {
    if (expenseId != null) 'expenseId': expenseId,
    if (expenseClientId != null) 'expenseClientId': expenseClientId,
  };

  @override
  List<Object?> get props => [expenseId, expenseClientId];
}

class CashTransferRef extends Equatable {
  const CashTransferRef.server(String this.transferId)
    : transferClientId = null;

  const CashTransferRef.client(String this.transferClientId)
    : transferId = null;

  factory CashTransferRef.of(CashTransferRow row) => row.isPending
      ? CashTransferRef.client(row.clientId ?? row.id)
      : CashTransferRef.server(row.id);

  final String? transferId;
  final String? transferClientId;

  Map<String, Object?> toJson() => {
    if (transferId != null) 'transferId': transferId,
    if (transferClientId != null) 'transferClientId': transferClientId,
  };

  @override
  List<Object?> get props => [transferId, transferClientId];
}

class CashPhotoRef extends Equatable {
  const CashPhotoRef.server(String this.photoId) : photoClientId = null;

  const CashPhotoRef.client(String this.photoClientId) : photoId = null;

  factory CashPhotoRef.of(CashPhotoRow row) => row.isPending
      ? CashPhotoRef.client(row.clientId ?? row.id)
      : CashPhotoRef.server(row.id);

  final String? photoId;
  final String? photoClientId;

  Map<String, Object?> toJson() => {
    if (photoId != null) 'photoId': photoId,
    if (photoClientId != null) 'photoClientId': photoClientId,
  };

  @override
  List<Object?> get props => [photoId, photoClientId];
}

/// Saisie d'une depense ou d'une avance (formulaire « Nouvelle depense », puis « Corriger »).
class CashExpenseDraft extends Equatable {
  const CashExpenseDraft({
    required this.amount,
    required this.date,
    required this.categoryId,
    this.tierId,
    this.beneficiaryName,
    this.note,
    this.noProofReasonCode,
    this.withPhoto = false,
  });

  final Decimal amount;
  final DateTime date;
  final String categoryId;

  /// Personne payee (categorie « avec personne »), choisie dans `site_people`.
  final String? tierId;

  /// Beneficiaire saisi librement (categorie sans personne, ou personne absente du chantier).
  final String? beneficiaryName;
  final String? note;

  /// Motif choisi quand aucun justificatif n'est joint (`withPhoto = false`).
  final String? noProofReasonCode;
  final bool withPhoto;

  @override
  List<Object?> get props => [
    amount,
    date,
    categoryId,
    tierId,
    beneficiaryName,
    note,
    noProofReasonCode,
    withPhoto,
  ];
}

/// Corps (`payload`) des operations `cashExpense` de `POST /sync/push` (ADR 0011, 0026).
///
/// Les montants partent en JSON avec leur valeur exacte (conversion de transport, aucun calcul) ;
/// jamais de numero ni d'auteur : le serveur seul les fixe.
abstract final class CashExpensePayloads {
  static Map<String, Object?> create({
    required String cashBoxId,
    required CashExpenseDraft draft,
    required DateTime now,
  }) => {
    'cashBoxId': cashBoxId,
    'clientCreatedAt': now.toUtc().toIso8601String(),
    'amount': _number(draft.amount),
    'date': DateOnlyTextConverter.format(draft.date),
    'categoryId': draft.categoryId,
    if (draft.tierId != null) 'tierId': draft.tierId,
    if ((draft.beneficiaryName ?? '').isNotEmpty)
      'beneficiaryName': draft.beneficiaryName,
    if ((draft.note ?? '').isNotEmpty) 'note': draft.note,
    if (!draft.withPhoto && (draft.noProofReasonCode ?? '').isNotEmpty)
      'noProofReasonCode': draft.noProofReasonCode,
    'withPhoto': draft.withPhoto,
  };

  /// `update` : nouvelles valeurs (`changes`) et valeurs vues par le telephone (`base`), pour la
  /// comparaison a trois valeurs du serveur (ADR 0011).
  static Map<String, Object?> update({
    required String cashBoxId,
    required CashExpenseRef ref,
    required DateTime now,
    required Map<String, Object?> changes,
    required Map<String, Object?> base,
  }) => {
    'cashBoxId': cashBoxId,
    ...ref.toJson(),
    'clientCreatedAt': now.toUtc().toIso8601String(),
    'changes': changes,
    'base': base,
  };

  static Map<String, Object?> cancel({
    required String cashBoxId,
    required CashExpenseRef ref,
    required DateTime now,
    required String reasonCode,
    String? reasonNote,
  }) => _transition(
    cashBoxId: cashBoxId,
    ref: ref,
    now: now,
    action: CashExpenseEntity.cancel,
    reasonCode: reasonCode,
    reasonNote: reasonNote,
  );

  static Map<String, Object?> resubmit({
    required String cashBoxId,
    required CashExpenseRef ref,
    required DateTime now,
    required String reply,
  }) => {
    'cashBoxId': cashBoxId,
    ...ref.toJson(),
    'clientCreatedAt': now.toUtc().toIso8601String(),
    'action': CashExpenseEntity.resubmit,
    'reply': reply,
  };

  static Map<String, Object?> move({
    required String cashBoxId,
    required CashExpenseRef ref,
    required DateTime now,
    required String targetCashBoxId,
    required String newExpenseClientId,
    String? tierId,
  }) => {
    'cashBoxId': cashBoxId,
    ...ref.toJson(),
    'clientCreatedAt': now.toUtc().toIso8601String(),
    'action': CashExpenseEntity.move,
    'targetCashBoxId': targetCashBoxId,
    'newExpenseClientId': newExpenseClientId,
    if (tierId != null) 'tierId': tierId,
  };

  static Map<String, Object?> _transition({
    required String cashBoxId,
    required CashExpenseRef ref,
    required DateTime now,
    required String action,
    String? reasonCode,
    String? reasonNote,
  }) => {
    'cashBoxId': cashBoxId,
    ...ref.toJson(),
    'clientCreatedAt': now.toUtc().toIso8601String(),
    'action': action,
    if (reasonCode != null) 'reasonCode': reasonCode,
    if ((reasonNote ?? '').isNotEmpty) 'reasonNote': reasonNote,
  };

  /// Valeur JSON d'un montant : `3500` reste `3500`, `3500.5` reste `3500.5`.
  static Object _number(Decimal value) => value.isInteger
      ? value.toBigInt().toInt()
      : double.parse(value.toString());
}

/// Corps des operations `cashTransfer` (restitution creee par le titulaire, confirmation ou
/// contestation d'une alimentation).
abstract final class CashTransferPayloads {
  static Map<String, Object?> createReturn({
    required String cashBoxId,
    required Decimal amount,
    required DateTime date,
    required String paymentMode,
    required DateTime now,
    String? reference,
    String? note,
  }) => {
    'cashBoxId': cashBoxId,
    'clientCreatedAt': now.toUtc().toIso8601String(),
    'kind': 'Return',
    'amount': CashExpensePayloads._number(amount),
    'date': DateOnlyTextConverter.format(date),
    'paymentMode': paymentMode,
    if ((reference ?? '').isNotEmpty) 'reference': reference,
    if ((note ?? '').isNotEmpty) 'note': note,
  };

  static Map<String, Object?> confirm({
    required String cashBoxId,
    required CashTransferRef ref,
    required DateTime now,
  }) => {
    'cashBoxId': cashBoxId,
    ...ref.toJson(),
    'clientCreatedAt': now.toUtc().toIso8601String(),
    'action': CashTransferEntity.confirm,
  };

  static Map<String, Object?> dispute({
    required String cashBoxId,
    required CashTransferRef ref,
    required DateTime now,
    required String reasonCode,
    String? reasonNote,
    Decimal? receivedAmount,
  }) => {
    'cashBoxId': cashBoxId,
    ...ref.toJson(),
    'clientCreatedAt': now.toUtc().toIso8601String(),
    'action': CashTransferEntity.dispute,
    'reasonCode': reasonCode,
    if ((reasonNote ?? '').isNotEmpty) 'reasonNote': reasonNote,
    if (receivedAmount != null)
      'receivedAmount': CashExpensePayloads._number(receivedAmount),
  };

  /// Annulation d'une restitution **jamais encore envoyee** par le titulaire (motif obligatoire,
  /// texte libre : contrat §7).
  static Map<String, Object?> cancel({
    required String cashBoxId,
    required CashTransferRef ref,
    required DateTime now,
    required String reasonNote,
  }) => {
    'cashBoxId': cashBoxId,
    ...ref.toJson(),
    'clientCreatedAt': now.toUtc().toIso8601String(),
    'action': CashTransferEntity.cancel,
    'reasonNote': reasonNote,
  };
}

/// Corps des operations `cashPhoto` (metadonnees seulement : le fichier part par
/// `CashPhotoUploadService`, hors synchronisation, ADR 0025).
abstract final class CashPhotoPayloads {
  static Map<String, Object?> create({
    required String cashBoxId,
    required CashExpenseRef expense,
    required DateTime now,
    required DateTime takenAt,
    required String contentType,
    required int sizeBytes,
    required String sha256,
  }) => {
    'cashBoxId': cashBoxId,
    ...expense.toJson(),
    'clientCreatedAt': now.toUtc().toIso8601String(),
    'takenAt': takenAt.toUtc().toIso8601String(),
    'contentType': contentType,
    'sizeBytes': sizeBytes,
    'sha256': sha256,
  };

  static Map<String, Object?> remove({
    required String cashBoxId,
    required CashPhotoRef ref,
    required DateTime now,
  }) => {
    'cashBoxId': cashBoxId,
    ...ref.toJson(),
    'clientCreatedAt': now.toUtc().toIso8601String(),
    'action': CashPhotoEntity.remove,
  };
}

/// Lecture d'une operation de la file d'envoi relative a la caisse.
extension CashOperationRowX on OutboxRow {
  bool get isCashExpenseOperation => entity == CashExpenseEntity.name;

  bool get isCashTransferOperation => entity == CashTransferEntity.name;

  bool get isCashPhotoOperation => entity == CashPhotoEntity.name;

  Map<String, Object?> get cashPayload {
    final decoded = jsonDecode(payloadJson);
    return decoded is Map ? Map<String, Object?>.from(decoded) : const {};
  }

  /// `cashBoxId` vise, pour les trois entites de la caisse.
  String? get cashBoxId => cashPayload['cashBoxId'] as String?;

  /// `cancel`, `resubmit`, `move` (depense), `confirm`, `dispute`, `cancel` (remise) ou `remove`
  /// (photo) pour une `transition`, sinon `null`.
  String? get cashTransitionAction =>
      operation == CashExpenseEntity.transition ||
          operation == CashTransferEntity.transition ||
          operation == CashPhotoEntity.transition
      ? cashPayload['action'] as String?
      : null;

  /// Depense visee par l'operation (identifiant serveur ou `clientId`). Pour un `create`, la
  /// depense est designee par le `clientId` de l'operation elle-meme.
  CashExpenseRef? get cashExpenseRef {
    if (!isCashExpenseOperation) return null;
    if (operation == CashExpenseEntity.create) {
      return CashExpenseRef.client(clientId);
    }
    final data = cashPayload;
    final id = data['expenseId'];
    if (id is String) return CashExpenseRef.server(id);
    final client = data['expenseClientId'];
    return client is String ? CashExpenseRef.client(client) : null;
  }

  CashTransferRef? get cashTransferRef {
    if (!isCashTransferOperation) return null;
    if (operation == CashTransferEntity.create) {
      return CashTransferRef.client(clientId);
    }
    final data = cashPayload;
    final id = data['transferId'];
    if (id is String) return CashTransferRef.server(id);
    final client = data['transferClientId'];
    return client is String ? CashTransferRef.client(client) : null;
  }

  /// Depense visee par une operation `cashPhoto` (`expenseId` ou `expenseClientId` du payload,
  /// distinct de l'identifiant de la photo elle-meme).
  CashExpenseRef? get cashPhotoExpenseRef {
    if (!isCashPhotoOperation) return null;
    final data = cashPayload;
    final id = data['expenseId'];
    if (id is String) return CashExpenseRef.server(id);
    final client = data['expenseClientId'];
    return client is String ? CashExpenseRef.client(client) : null;
  }

  CashPhotoRef? get cashPhotoRef {
    if (!isCashPhotoOperation) return null;
    if (operation == CashPhotoEntity.create) {
      return CashPhotoRef.client(clientId);
    }
    final data = cashPayload;
    final id = data['photoId'];
    if (id is String) return CashPhotoRef.server(id);
    final client = data['photoClientId'];
    return client is String ? CashPhotoRef.client(client) : null;
  }

  /// Vrai si l'operation vise la depense [row] (par son identifiant serveur ou son `clientId`).
  bool targetsExpense(CashExpenseRow row) {
    final ref = cashExpenseRef;
    if (ref == null) return false;
    return (ref.expenseId != null && ref.expenseId == row.id) ||
        (ref.expenseClientId != null &&
            (ref.expenseClientId == row.clientId ||
                ref.expenseClientId == row.id));
  }

  /// Vrai si l'operation vise la remise [row] (par son identifiant serveur ou son `clientId`).
  bool targetsTransfer(CashTransferRow row) {
    final ref = cashTransferRef;
    if (ref == null) return false;
    return (ref.transferId != null && ref.transferId == row.id) ||
        (ref.transferClientId != null &&
            (ref.transferClientId == row.clientId ||
                ref.transferClientId == row.id));
  }
}

/// Modification calculee entre l'etat affiche d'une depense et la saisie corrigee.
class CashExpenseEdit extends Equatable {
  const CashExpenseEdit({required this.changes, required this.base});

  final Map<String, Object?> changes;
  final Map<String, Object?> base;

  bool get isEmpty => changes.isEmpty;

  /// Compare [shown] (etat affiche) a [draft] : seuls les champs **differents** sont envoyes.
  static CashExpenseEdit diff(CashExpenseRow shown, CashExpenseDraft draft) {
    final changes = <String, Object?>{};
    final base = <String, Object?>{};

    if (shown.amount != draft.amount) {
      changes[CashExpenseFieldNames.amount] = CashExpensePayloads._number(
        draft.amount,
      );
      base[CashExpenseFieldNames.amount] = CashExpensePayloads._number(
        shown.amount,
      );
    }
    final shownDate = DateOnlyTextConverter.format(shown.date);
    final draftDate = DateOnlyTextConverter.format(draft.date);
    if (shownDate != draftDate) {
      changes[CashExpenseFieldNames.date] = draftDate;
      base[CashExpenseFieldNames.date] = shownDate;
    }
    if (shown.categoryId != draft.categoryId) {
      changes[CashExpenseFieldNames.categoryId] = draft.categoryId;
      base[CashExpenseFieldNames.categoryId] = shown.categoryId;
    }
    if (shown.tierId != draft.tierId) {
      changes[CashExpenseFieldNames.tierId] = draft.tierId;
      base[CashExpenseFieldNames.tierId] = shown.tierId;
    }
    final newBeneficiary = _blankToNull(draft.beneficiaryName);
    if (_blankToNull(shown.beneficiaryName) != newBeneficiary) {
      changes[CashExpenseFieldNames.beneficiaryName] = newBeneficiary;
      base[CashExpenseFieldNames.beneficiaryName] = _blankToNull(
        shown.beneficiaryName,
      );
    }
    final newNote = _blankToNull(draft.note);
    if (_blankToNull(shown.note) != newNote) {
      changes[CashExpenseFieldNames.note] = newNote;
      base[CashExpenseFieldNames.note] = _blankToNull(shown.note);
    }
    final newReason = _blankToNull(draft.noProofReasonCode);
    if (_blankToNull(shown.noProofReasonCode) != newReason) {
      changes[CashExpenseFieldNames.noProofReasonCode] = newReason;
      base[CashExpenseFieldNames.noProofReasonCode] = _blankToNull(
        shown.noProofReasonCode,
      );
    }
    return CashExpenseEdit(changes: changes, base: base);
  }

  static String? _blankToNull(String? text) {
    final trimmed = text?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }

  @override
  List<Object?> get props => [changes, base];
}

/// Saisie reconstituee a partir de la ligne connue du serveur [row] et des modifications de
/// l'utilisateur [changes] (`changes` d'une operation `update` en conflit) : sert a « Refaire ma
/// modification » (« A verifier »).
CashExpenseDraft draftFromExpenseRow(
  CashExpenseRow row, {
  Map<String, Object?> changes = const {},
}) {
  final amount = changes[CashExpenseFieldNames.amount];
  final date = changes[CashExpenseFieldNames.date];
  return CashExpenseDraft(
    amount: amount == null ? row.amount : Decimal.parse('$amount'),
    date: date is String ? DateOnlyTextConverter.parse(date) : row.date,
    categoryId:
        changes[CashExpenseFieldNames.categoryId] as String? ?? row.categoryId,
    tierId: changes.containsKey(CashExpenseFieldNames.tierId)
        ? changes[CashExpenseFieldNames.tierId] as String?
        : row.tierId,
    beneficiaryName: changes.containsKey(CashExpenseFieldNames.beneficiaryName)
        ? changes[CashExpenseFieldNames.beneficiaryName] as String?
        : row.beneficiaryName,
    note: changes.containsKey(CashExpenseFieldNames.note)
        ? changes[CashExpenseFieldNames.note] as String?
        : row.note,
    noProofReasonCode:
        changes.containsKey(CashExpenseFieldNames.noProofReasonCode)
        ? changes[CashExpenseFieldNames.noProofReasonCode] as String?
        : row.noProofReasonCode,
    withPhoto: row.photoCount + row.pendingPhotoCount > 0,
  );
}

/// Saisie reconstituee a partir de la charge utile d'un `create` refuse (« Corriger ma saisie »,
/// « A verifier »). `null` si le montant ou la date sont illisibles.
CashExpenseDraft? draftFromExpenseCreatePayload(Map<String, Object?> payload) {
  final amount = Decimal.tryParse('${payload[CashExpenseFieldNames.amount]}');
  final date = payload[CashExpenseFieldNames.date];
  final categoryId = payload[CashExpenseFieldNames.categoryId];
  if (amount == null || date is! String || categoryId is! String) return null;
  return CashExpenseDraft(
    amount: amount,
    date: DateOnlyTextConverter.parse(date),
    categoryId: categoryId,
    tierId: payload[CashExpenseFieldNames.tierId] as String?,
    beneficiaryName: payload[CashExpenseFieldNames.beneficiaryName] as String?,
    note: payload[CashExpenseFieldNames.note] as String?,
    noProofReasonCode:
        payload[CashExpenseFieldNames.noProofReasonCode] as String?,
    withPhoto: payload['withPhoto'] == true,
  );
}

/// Saisie d'une restitution (formulaire « Nouvelle restitution », puis « Corriger ma saisie »).
class CashReturnDraft extends Equatable {
  const CashReturnDraft({
    required this.amount,
    required this.date,
    required this.paymentMode,
    this.reference,
    this.note,
  });

  final Decimal amount;
  final DateTime date;
  final String paymentMode;
  final String? reference;
  final String? note;

  @override
  List<Object?> get props => [amount, date, paymentMode, reference, note];
}

/// Saisie reconstituee a partir de la charge utile d'un `create` de restitution refuse
/// (« Corriger ma saisie », « A verifier »). `null` si le montant, la date ou le mode de paiement
/// sont illisibles.
CashReturnDraft? draftFromReturnCreatePayload(Map<String, Object?> payload) {
  final amount = Decimal.tryParse('${payload['amount']}');
  final date = payload['date'];
  final paymentMode = payload['paymentMode'];
  if (amount == null || date is! String || paymentMode is! String) return null;
  return CashReturnDraft(
    amount: amount,
    date: DateOnlyTextConverter.parse(date),
    paymentMode: paymentMode,
    reference: payload['reference'] as String?,
    note: payload['note'] as String?,
  );
}
