import 'package:chantier_mobile/database/app_database.dart';
import 'package:chantier_mobile/features/sites/data/sync_decoder.dart';
import 'package:decimal/decimal.dart';

// Decodage des lignes `cashCategory`, `sitePerson`, `cashBox`, `cashTransfer`, `cashExpense` et
// `cashPhoto` de la synchronisation (ADR 0023, 0025, 0026).
//
// Lues **a la main depuis le JSON**, comme les lignes de materiaux (`materials_sync_decoder.dart`)
// et pour la meme raison : `marks` est une liste de codes que le telephone doit afficher tels que
// recus, meme inconnus (un code ajoute plus tard par le serveur ne doit pas disparaitre). `cashBox`
// a en plus **deux formes** (contrat §7) : complete pour le titulaire (`CashBoxResponse`, tous les
// montants presents), reduite pour la direction (`CashBoxOverviewSyncData`, aucun montant) ;
// la forme est detectee par la presence de la cle `balance`, propre a la forme complete.

CashCategoryRow cashCategoryRowFromJson(
  Map<String, Object?> json,
  int version,
) {
  try {
    return CashCategoryRow(
      id: _requiredString(json, 'id', 'cashCategory'),
      nameFr: _requiredString(json, 'nameFr', 'cashCategory'),
      nameAr: _optionalString(json, 'nameAr'),
      requiresPerson: json['requiresPerson'] as bool? ?? false,
      requiresNote: json['requiresNote'] as bool? ?? false,
      systemCode: _optionalString(json, 'systemCode'),
      sortOrder: json['sortOrder'] as int? ?? 0,
      isActive: json['isActive'] as bool? ?? true,
      version: version,
    );
  } on TypeError {
    throw const SyncDecodeException('cashCategory');
  }
}

/// Personne affectee a un chantier du titulaire (`SyncSitePersonData`) : les metiers (`trades`,
/// une liste `{nameFr, nameAr}`) sont reunis en deux textes affiches, jamais relus par metier.
SitePersonRow sitePersonRowFromJson(Map<String, Object?> json, int version) {
  try {
    final namesFr = <String>[];
    final namesAr = <String>[];
    final trades = json['trades'];
    if (trades is List) {
      for (final trade in trades) {
        final map = _map(trade);
        final nameFr = _optionalString(map, 'nameFr');
        if (nameFr != null) namesFr.add(nameFr);
        final nameAr = _optionalString(map, 'nameAr');
        if (nameAr != null) namesAr.add(nameAr);
      }
    }
    return SitePersonRow(
      id: _requiredString(json, 'id', 'sitePerson'),
      siteId: _requiredString(json, 'siteId', 'sitePerson'),
      tierId: _requiredString(json, 'tierId', 'sitePerson'),
      fullName: _requiredString(json, 'fullName', 'sitePerson'),
      tradeNamesFr: namesFr.join(', '),
      tradeNamesAr: namesAr.isEmpty ? null : namesAr.join(', '),
      isActive: json['isActive'] as bool? ?? true,
      version: version,
    );
  } on TypeError {
    throw const SyncDecodeException('sitePerson');
  }
}

/// Caisse (`CashBoxResponse` complete pour le titulaire, `CashBoxOverviewSyncData` reduite pour
/// la direction) : forme detectee par la presence de `balance`.
CashBoxRow cashBoxRowFromJson(Map<String, Object?> json, int version) {
  try {
    final full = json.containsKey('balance');
    return CashBoxRow(
      id: _requiredString(json, 'id', 'cashBox'),
      clientId: full ? _optionalString(json, 'clientId') : null,
      number: _requiredString(json, 'number', 'cashBox'),
      siteId: _requiredString(json, 'siteId', 'cashBox'),
      siteCode: _requiredString(json, 'siteCode', 'cashBox'),
      siteName: _requiredString(json, 'siteName', 'cashBox'),
      siteNameAr: _optionalString(json, 'siteNameAr'),
      holderUserId: _requiredString(json, 'holderUserId', 'cashBox'),
      holderName: _requiredString(json, 'holderName', 'cashBox'),
      status: _requiredString(json, 'status', 'cashBox'),
      // `DateOnly` du serveur, texte brut `yyyy-MM-dd` : jamais relu par date (pas de colonne
      // `date_only_text` ici, seulement affiche).
      openedOn: full ? _optionalString(json, 'openedOn') : null,
      closedAt: full ? _dateTime(json['closedAt']) : null,
      closedByName: full ? _optionalString(json, 'closedByName') : null,
      lowBalanceThreshold: full
          ? _decimal(json['lowBalanceThreshold'], 2)
          : null,
      balance: full ? _decimal(json['balance'], 2) : null,
      available: full ? _decimal(json['available'], 2) : null,
      pendingFundingAmount: full
          ? _decimal(json['pendingFundingAmount'], 2)
          : null,
      pendingReturnAmount: full
          ? _decimal(json['pendingReturnAmount'], 2)
          : null,
      receivedAmount: full ? _decimal(json['receivedAmount'], 2) : null,
      returnedAmount: full ? _decimal(json['returnedAmount'], 2) : null,
      spentAmount: full ? _decimal(json['spentAmount'], 2) : null,
      toControlCount: full ? json['toControlCount'] as int? : null,
      toControlAmount: full ? _decimal(json['toControlAmount'], 2) : null,
      rejectedAmount: full ? _decimal(json['rejectedAmount'], 2) : null,
      lastHolderOperationAt: full
          ? _dateTime(json['lastHolderOperationAt'])
          : null,
      marks: full ? (_stringList(json['marks']) ?? const []) : const [],
      version: version,
      createdAt: full ? _dateTime(json['createdAt']) : null,
      createdByName: full ? _optionalString(json, 'createdByName') : null,
    );
  } on TypeError {
    throw const SyncDecodeException('cashBox');
  } on FormatException {
    throw const SyncDecodeException('cashBox');
  }
}

/// Caisse renvoyee par `POST /sync/push` (toujours la forme complete : seul le titulaire pousse).
CashBoxRow decodeCashBoxResource(Object? resource) {
  final map = _map(resource);
  if (map == null) throw const SyncDecodeException('cashBox');
  final version = int.tryParse('${map['version']}');
  if (version == null) throw const SyncDecodeException('cashBox');
  return cashBoxRowFromJson(map, version);
}

/// Remise (`CashTransferResponse`).
CashTransferRow cashTransferRowFromJson(
  Map<String, Object?> json,
  int version,
) {
  try {
    final dispute = _map(json['dispute']);
    final cancellation = _map(json['cancellation']);
    final amount = _decimal(json['amount'], 2);
    if (amount == null) {
      throw const SyncDecodeException('cashTransfer');
    }

    return CashTransferRow(
      id: _requiredString(json, 'id', 'cashTransfer'),
      clientId: _optionalString(json, 'clientId'),
      clientCreatedAt: _dateTime(json['clientCreatedAt']),
      cashBoxId: _requiredString(json, 'cashBoxId', 'cashTransfer'),
      siteId: _requiredString(json, 'siteId', 'cashTransfer'),
      siteCode: _requiredString(json, 'siteCode', 'cashTransfer'),
      kind: _requiredString(json, 'kind', 'cashTransfer'),
      number: _optionalString(json, 'number'),
      amount: amount,
      date: _dateOnly(
        _requiredString(json, 'date', 'cashTransfer'),
        'cashTransfer',
      ),
      paymentMode: _requiredString(json, 'paymentMode', 'cashTransfer'),
      reference: _optionalString(json, 'reference'),
      note: _optionalString(json, 'note'),
      status: _requiredString(json, 'status', 'cashTransfer'),
      observedByDirection: json['observedByDirection'] as bool? ?? false,
      disputeReasonCode: _optionalString(dispute, 'reasonCode'),
      disputeNote: _optionalString(dispute, 'note'),
      disputeReceivedAmount: _decimal(dispute?['receivedAmount'], 2),
      disputedAt: _dateTime(dispute?['at']),
      disputedByName: _optionalString(dispute, 'byName'),
      confirmedAt: _dateTime(json['confirmedAt']),
      confirmedByName: _optionalString(json, 'confirmedByName'),
      cancelReasonCode: _optionalString(cancellation, 'reasonCode'),
      cancelNote: _optionalString(cancellation, 'note'),
      cancelledAt: _dateTime(cancellation?['at']),
      cancelledByName: _optionalString(cancellation, 'byName'),
      marks: _stringList(json['marks']) ?? const [],
      version: version,
      isPending: false,
      createdAt:
          _dateTime(json['createdAt']) ??
          (throw const SyncDecodeException('cashTransfer')),
      createdByName: _optionalString(json, 'createdByName'),
    );
  } on TypeError {
    throw const SyncDecodeException('cashTransfer');
  } on FormatException {
    throw const SyncDecodeException('cashTransfer');
  }
}

/// Remise renvoyee par `POST /sync/push` : meme forme que la ligne `cashTransfer` du pull.
CashTransferRow decodeCashTransferResource(Object? resource) {
  final map = _map(resource);
  if (map == null) throw const SyncDecodeException('cashTransfer');
  final version = int.tryParse('${map['version']}');
  if (version == null) throw const SyncDecodeException('cashTransfer');
  return cashTransferRowFromJson(map, version);
}

/// Depense (`CashExpenseResponse`), sans la marque `PossibleDuplicate` (jamais envoyee par la
/// synchronisation, contrat §7).
CashExpenseRow cashExpenseRowFromJson(Map<String, Object?> json, int version) {
  try {
    final review = _map(json['review']);
    final cancellation = _map(json['cancellation']);
    final movedTo = _map(json['movedTo']);
    final movedFrom = _map(json['movedFrom']);
    final amount = _decimal(json['amount'], 2);
    if (amount == null) {
      throw const SyncDecodeException('cashExpense');
    }

    return CashExpenseRow(
      id: _requiredString(json, 'id', 'cashExpense'),
      clientId: _optionalString(json, 'clientId'),
      clientCreatedAt: _dateTime(json['clientCreatedAt']),
      cashBoxId: _requiredString(json, 'cashBoxId', 'cashExpense'),
      siteId: _requiredString(json, 'siteId', 'cashExpense'),
      siteCode: _requiredString(json, 'siteCode', 'cashExpense'),
      holderUserId: _requiredString(json, 'holderUserId', 'cashExpense'),
      holderName: _requiredString(json, 'holderName', 'cashExpense'),
      number: _optionalString(json, 'number'),
      amount: amount,
      date: _dateOnly(
        _requiredString(json, 'date', 'cashExpense'),
        'cashExpense',
      ),
      categoryId: _requiredString(json, 'categoryId', 'cashExpense'),
      categoryNameFr: _requiredString(json, 'categoryNameFr', 'cashExpense'),
      categoryNameAr: _optionalString(json, 'categoryNameAr'),
      tierId: _optionalString(json, 'tierId'),
      beneficiaryName: _optionalString(json, 'beneficiaryName'),
      note: _optionalString(json, 'note'),
      noProofReasonCode: _optionalString(json, 'noProofReasonCode'),
      status: _requiredString(json, 'status', 'cashExpense'),
      reviewReasonCode: _optionalString(review, 'reasonCode'),
      reviewNote: _optionalString(review, 'note'),
      reviewedAt: _dateTime(review?['at']),
      reviewedByName: _optionalString(review, 'byName'),
      holderReply: _optionalString(json, 'holderReply'),
      cancelReasonCode: _optionalString(cancellation, 'reasonCode'),
      cancelNote: _optionalString(cancellation, 'note'),
      cancelledAt: _dateTime(cancellation?['at']),
      cancelledByName: _optionalString(cancellation, 'byName'),
      movedToExpenseId: _optionalString(movedTo, 'expenseId'),
      movedToCashBoxId: _optionalString(movedTo, 'cashBoxId'),
      movedToSiteCode: _optionalString(movedTo, 'siteCode'),
      movedToNumber: _optionalString(movedTo, 'number'),
      movedFromExpenseId: _optionalString(movedFrom, 'expenseId'),
      movedFromCashBoxId: _optionalString(movedFrom, 'cashBoxId'),
      movedFromSiteCode: _optionalString(movedFrom, 'siteCode'),
      movedFromNumber: _optionalString(movedFrom, 'number'),
      photoCount: json['photoCount'] as int? ?? 0,
      pendingPhotoCount: json['pendingPhotoCount'] as int? ?? 0,
      marks: _stringList(json['marks']) ?? const [],
      version: version,
      isPending: false,
      createdAt:
          _dateTime(json['createdAt']) ??
          (throw const SyncDecodeException('cashExpense')),
      createdByName: _optionalString(json, 'createdByName'),
      updatedAt: _dateTime(json['updatedAt']),
      updatedByName: _optionalString(json, 'updatedByName'),
    );
  } on TypeError {
    throw const SyncDecodeException('cashExpense');
  } on FormatException {
    throw const SyncDecodeException('cashExpense');
  }
}

/// Depense renvoyee par `POST /sync/push` : meme forme que la ligne `cashExpense` du pull.
CashExpenseRow decodeCashExpenseResource(Object? resource) {
  final map = _map(resource);
  if (map == null) throw const SyncDecodeException('cashExpense');
  final version = int.tryParse('${map['version']}');
  if (version == null) throw const SyncDecodeException('cashExpense');
  return cashExpenseRowFromJson(map, version);
}

/// Justificatif de depense (`CashPhotoResponse`) : metadonnees seulement.
CashPhotoRow cashPhotoRowFromJson(Map<String, Object?> json, int version) {
  try {
    return CashPhotoRow(
      id: _requiredString(json, 'id', 'cashPhoto'),
      clientId: _optionalString(json, 'clientId'),
      expenseId: _requiredString(json, 'expenseId', 'cashPhoto'),
      cashBoxId: _requiredString(json, 'cashBoxId', 'cashPhoto'),
      siteId: _requiredString(json, 'siteId', 'cashPhoto'),
      takenAt:
          _dateTime(json['takenAt']) ??
          (throw const SyncDecodeException('cashPhoto')),
      contentType: _optionalString(json, 'contentType') ?? 'image/jpeg',
      sizeBytes: json['sizeBytes'] is int ? json['sizeBytes']! as int : null,
      contentStatus: _optionalString(json, 'contentStatus') ?? 'Pending',
      version: version,
      isPending: false,
    );
  } on TypeError {
    throw const SyncDecodeException('cashPhoto');
  } on FormatException {
    throw const SyncDecodeException('cashPhoto');
  }
}

/// Justificatif renvoye par `POST /sync/push` ou `PUT .../content` : meme forme que la ligne
/// `cashPhoto` du pull.
CashPhotoRow decodeCashPhotoResource(Object? resource) {
  final map = _map(resource);
  if (map == null) throw const SyncDecodeException('cashPhoto');
  final version = int.tryParse('${map['version']}');
  if (version == null) throw const SyncDecodeException('cashPhoto');
  return cashPhotoRowFromJson(map, version);
}

/// Enveloppe d'un resultat de push de la caisse (`CashSyncResource`, contrat §7) : la depense ou
/// la remise touchee, l'originale d'un deplacement (`move`) et **les caisses impactees**, dans
/// la forme vue par l'appelant (le solde d'une caisse change a chaque operation).
class DecodedCashSyncResource {
  const DecodedCashSyncResource({
    this.expense,
    this.previousExpense,
    this.transfer,
    required this.cashBoxes,
  });

  final CashExpenseRow? expense;
  final CashExpenseRow? previousExpense;
  final CashTransferRow? transfer;
  final List<CashBoxRow> cashBoxes;
}

DecodedCashSyncResource decodeCashSyncResource(Object? resource) {
  final map = _map(resource);
  if (map == null) throw const SyncDecodeException('cashBox');

  final expenseJson = _map(map['expense']);
  final previousJson = _map(map['previousExpense']);
  final transferJson = _map(map['transfer']);
  final boxesRaw = map['cashBoxes'];

  return DecodedCashSyncResource(
    expense: expenseJson == null
        ? null
        : decodeCashExpenseResource(expenseJson),
    previousExpense: previousJson == null
        ? null
        : decodeCashExpenseResource(previousJson),
    transfer: transferJson == null
        ? null
        : decodeCashTransferResource(transferJson),
    cashBoxes: [
      if (boxesRaw is List)
        for (final item in boxesRaw)
          if (_map(item) case var box?) decodeCashBoxResource(box),
    ],
  );
}

// --- Lecture tolerante -----------------------------------------------------------------------

Map<String, Object?>? _map(Object? value) =>
    value is Map ? Map<String, Object?>.from(value) : null;

String _requiredString(Map<String, Object?>? json, String key, String entity) {
  final value = json?[key];
  if (value is String && value.isNotEmpty) return value;
  throw SyncDecodeException(entity);
}

String? _optionalString(Map<String, Object?>? json, String key) {
  final value = json?[key];
  return value is String && value.isNotEmpty ? value : null;
}

List<String>? _stringList(Object? value) {
  if (value is! List) return null;
  return [
    for (final item in value)
      if (item is String) item,
  ];
}

/// Nombre JSON -> decimal texte a l'echelle du contrat. Conversion de transport uniquement :
/// aucune arithmetique sur la valeur (regle 3).
Decimal? _decimal(Object? value, int scale) {
  if (value is num) return Decimal.parse(value.toStringAsFixed(scale));
  if (value is String) return Decimal.tryParse(value);
  return null;
}

/// `2026-11-26` (date metier sans fuseau) -> date UTC a minuit, sans glissement de fuseau.
DateTime _dateOnly(String text, String entity) {
  final match = RegExp(r'^(\d{4})-(\d{2})-(\d{2})').firstMatch(text);
  if (match == null) throw SyncDecodeException(entity);
  return DateTime.utc(
    int.parse(match.group(1)!),
    int.parse(match.group(2)!),
    int.parse(match.group(3)!),
  );
}

DateTime? _dateTime(Object? value) =>
    value is String ? DateTime.parse(value).toUtc() : null;
