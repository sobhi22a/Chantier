import 'dart:async';
import 'dart:convert';

import 'package:chantier_mobile/core/l10n/unit_names.dart';
import 'package:chantier_mobile/l10n/generated/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Libelles traduits des valeurs stables du contrat (roles, types de local, types d'ouvrage).
/// Une valeur inconnue (ajoutee cote serveur apres cette version) est affichee **telle que recue**
/// plutot que de faire echouer l'ecran.

/// Valeurs `roomType` du contrat, dans l'ordre propose a la saisie (CA-011.1).
const List<String> roomTypeValues = [
  'Classroom',
  'Corridor',
  'Canteen',
  'Refectory',
  'Kitchen',
  'Office',
  'Sanitary',
  'TechnicalRoom',
  'Facade',
  'Floor',
  'Apartment',
  'Bedroom',
  'Other',
];

/// Type de local cree par un utilisateur (liste tenue par le serveur, memorisee sur le telephone).
class RoomTypeName {
  const RoomTypeName({
    required this.code,
    required this.nameFr,
    this.nameAr,
    this.isActive = true,
  });

  factory RoomTypeName.fromJson(Map<String, Object?> json) => RoomTypeName(
    code: json['code']! as String,
    nameFr: json['nameFr']! as String,
    nameAr: json['nameAr'] as String?,
    isActive: json['isActive'] as bool? ?? true,
  );

  final String code;
  final String nameFr;
  final String? nameAr;
  final bool isActive;

  Map<String, Object?> toJson() => {
    'code': code,
    'nameFr': nameFr,
    'nameAr': nameAr,
    'isActive': isActive,
  };
}

/// Noms des types de local ajoutes apres cette version de l'application : le serveur donne le
/// code (`roomType` d'une zone) et les noms ; les ecrans les affichent comme les types de depart.
abstract final class RoomTypeNames {
  static const String _prefsKey = 'room_types';

  static Map<String, RoomTypeName> _all = const {};
  static SharedPreferences? _prefs;

  /// Reprend la liste memorisee (noms et types disponibles hors ligne) et la memorise ensuite.
  static void attach(SharedPreferences prefs) {
    _prefs = prefs;
    final json = prefs.getString(_prefsKey);
    if (json == null) return;
    try {
      _all = {
        for (final item in jsonDecode(json) as List<Object?>)
          (item! as Map<String, Object?>)['code']! as String:
              RoomTypeName.fromJson(item as Map<String, Object?>),
      };
    } on Object {
      _all = const {};
    }
  }

  static void replace(Iterable<RoomTypeName> types) {
    _all = {for (final type in types) type.code: type};
    unawaited(
      _prefs?.setString(
        _prefsKey,
        jsonEncode([for (final type in _all.values) type.toJson()]),
      ),
    );
  }

  /// Ajoute (ou remplace) un type, sans toucher aux autres.
  static void add(RoomTypeName type) => replace([..._all.values, type]);

  /// Types ajoutes (hors types de depart) encore proposes a la saisie.
  static List<String> get customCodes => [
    for (final type in _all.values)
      if (type.isActive && !roomTypeValues.contains(type.code)) type.code,
  ];

  static String? label(String languageCode, String code) {
    final type = _all[code];
    if (type == null) return null;
    final ar = type.nameAr;
    return languageCode == 'ar' && ar != null && ar.isNotEmpty
        ? ar
        : type.nameFr;
  }
}

/// Types proposes a la saisie : ceux de depart, puis ceux ajoutes, « Autre » en dernier.
List<String> roomTypeChoices() {
  final base = roomTypeValues.where((type) => type != 'Other');
  return [...base, ...RoomTypeNames.customCodes, 'Other'];
}

String roomTypeLabel(AppLocalizations l10n, String value) => switch (value) {
  'Classroom' => l10n.roomTypeClassroom,
  'Corridor' => l10n.roomTypeCorridor,
  'Canteen' => l10n.roomTypeCanteen,
  'Refectory' => l10n.roomTypeRefectory,
  'Kitchen' => l10n.roomTypeKitchen,
  'Office' => l10n.roomTypeOffice,
  'Sanitary' => l10n.roomTypeSanitary,
  'TechnicalRoom' => l10n.roomTypeTechnicalRoom,
  'Facade' => l10n.roomTypeFacade,
  'Floor' => l10n.roomTypeFloor,
  'Apartment' => l10n.roomTypeApartment,
  'Bedroom' => l10n.roomTypeBedroom,
  'Other' => l10n.roomTypeOther,
  _ => RoomTypeNames.label(l10n.localeName, value) ?? value,
};

String roleLabel(AppLocalizations l10n, String value) => switch (value) {
  'Admin' => l10n.roleAdmin,
  'Direction' => l10n.roleDirection,
  'ConducteurTravaux' => l10n.roleConducteurTravaux,
  'Achats' => l10n.roleAchats,
  'ChefChantier' => l10n.roleChefChantier,
  'ChefEquipe' => l10n.roleChefEquipe,
  _ => value,
};

String siteTypeLabel(AppLocalizations l10n, String value) => switch (value) {
  'School' => l10n.siteTypeSchool,
  'Housing' => l10n.siteTypeHousing,
  'PublicFacility' => l10n.siteTypePublicFacility,
  'Other' => l10n.siteTypeOther,
  _ => value,
};

// --- Demandes de materiaux et livraisons ----------------------------------------------------
// Les valeurs sont les chaines stables du contrat ; une valeur inconnue (ajoutee cote serveur
// apres cette version) est affichee telle que recue.

String requestStatusLabel(AppLocalizations l10n, String value) =>
    switch (value) {
      'Requested' => l10n.requestStatusRequested,
      'Validated' => l10n.requestStatusValidated,
      'Rejected' => l10n.requestStatusRejected,
      'Ordered' => l10n.requestStatusOrdered,
      'PartiallyDelivered' => l10n.requestStatusPartiallyDelivered,
      'Delivered' => l10n.requestStatusDelivered,
      'Received' => l10n.requestStatusReceived,
      'Cancelled' => l10n.requestStatusCancelled,
      _ => value,
    };

String priorityLabel(AppLocalizations l10n, String value) => switch (value) {
  'Normal' => l10n.priorityNormal,
  'Urgent' => l10n.priorityUrgent,
  'Blocking' => l10n.priorityBlocking,
  _ => value,
};

String deliveryStatusLabel(AppLocalizations l10n, String value) =>
    switch (value) {
      'Recorded' => l10n.deliveryStatusRecorded,
      'Cancelled' => l10n.deliveryStatusCancelled,
      _ => value,
    };

String conformityLabel(AppLocalizations l10n, String value) => switch (value) {
  'Conform' => l10n.conformityConform,
  'WithReserve' => l10n.conformityWithReserve,
  _ => value,
};

/// Libelle court d'une unite du referentiel (`sac`, `t`, `m2`...) ; code inconnu : tel que recu.
String unitLabel(AppLocalizations l10n, String code) =>
    UnitNames.symbol(l10n.localeName, code) ?? _builtInUnitLabel(l10n, code);

String _builtInUnitLabel(AppLocalizations l10n, String code) => switch (code) {
  'u' => l10n.unitPiece,
  'ml' => l10n.unitLinearMeter,
  'm2' => l10n.unitSquareMeter,
  'm3' => l10n.unitCubicMeter,
  'kg' => l10n.unitKilogram,
  't' => l10n.unitTonne,
  'sac' => l10n.unitBag,
  'l' => l10n.unitLiter,
  'h' => l10n.unitHour,
  'j' => l10n.unitDay,
  'pj' => l10n.unitManDay,
  'ft' => l10n.unitLumpSum,
  _ => code,
};

String productCategoryLabel(AppLocalizations l10n, String value) =>
    switch (value) {
      'Binders' => l10n.productCategoryBinders,
      'Steel' => l10n.productCategorySteel,
      'Masonry' => l10n.productCategoryMasonry,
      'Aggregates' => l10n.productCategoryAggregates,
      'Admixtures' => l10n.productCategoryAdmixtures,
      'FinishingWorks' => l10n.productCategoryFinishingWorks,
      'Other' => l10n.productCategoryOther,
      _ => value,
    };

/// Motif d'un refus, d'une annulation, d'un solde ou d'une reserve (codes ouverts : les listes
/// viennent de `GET /settings/materials`). Un code inconnu est affiche tel que recu.
String reasonLabel(AppLocalizations l10n, String code) => switch (code) {
  'AlreadyOrdered' => l10n.reasonAlreadyOrdered,
  'StockSufficient' => l10n.reasonStockSufficient,
  'QuantityToReview' => l10n.reasonQuantityToReview,
  'OverBudget' => l10n.reasonOverBudget,
  'EntryError' => l10n.reasonEntryError,
  'NoLongerNeeded' => l10n.reasonNoLongerNeeded,
  'Duplicate' => l10n.reasonDuplicate,
  'SupplierUnavailable' => l10n.reasonSupplierUnavailable,
  'PriceRefused' => l10n.reasonPriceRefused,
  'SupplierWillNotDeliver' => l10n.reasonSupplierWillNotDeliver,
  'QuantitySufficient' => l10n.reasonQuantitySufficient,
  'DoubleEntry' => l10n.reasonDoubleEntry,
  'QuantityError' => l10n.reasonQuantityError,
  'RefusedAtReception' => l10n.reasonRefusedAtReception,
  'QuantityMissing' => l10n.reasonQuantityMissing,
  'DamagedProduct' => l10n.reasonDamagedProduct,
  'WrongProduct' => l10n.reasonWrongProduct,
  'Other' => l10n.reasonOther,
  _ => code,
};

/// Evenement de l'historique d'une demande (`Created`, `Approved`...) ; type inconnu : tel que recu.
String requestEventLabel(AppLocalizations l10n, String type) => switch (type) {
  'Created' => l10n.historyCreated,
  'Edited' => l10n.historyEdited,
  'Approved' => l10n.historyApproved,
  'QuantityAdjusted' => l10n.historyQuantityAdjusted,
  'Rejected' => l10n.historyRejected,
  'Cancelled' => l10n.historyCancelled,
  'Received' => l10n.historyReceived,
  'Ordered' => l10n.historyOrdered,
  'DeliveryRegistered' => l10n.historyDeliveryRegistered,
  'DeliveryEdited' => l10n.historyDeliveryEdited,
  'DeliveryCancelled' => l10n.historyDeliveryCancelled,
  'DeliveryAttached' => l10n.historyDeliveryAttached,
  'StatusRecomputed' => l10n.historyStatusRecomputed,
  'PhotoAdded' => l10n.historyPhotoAdded,
  'SubStatusChanged' => l10n.historySubStatusChanged,
  _ => type,
};

/// Champ modifiable d'une demande, tel que nomme dans `changes` : champ inconnu : tel que recu.
String requestFieldLabel(AppLocalizations l10n, String field) =>
    switch (field) {
      'quantity' => l10n.fieldQuantity,
      'zoneId' || 'zone' => l10n.fieldZone,
      'neededBy' => l10n.fieldNeededBy,
      'priority' => l10n.fieldPriority,
      'note' => l10n.fieldNote,
      'productId' || 'freeProductName' || 'product' => l10n.fieldProduct,
      'deliveryDate' => l10n.fieldDeliveryDate,
      'deliveryNoteNumber' => l10n.fieldDeliveryNote,
      'conformity' => l10n.fieldConformity,
      'reserveReasonCode' => l10n.fieldReserveReason,
      'reserveNote' => l10n.fieldReserveNote,
      'orderNumber' => l10n.fieldOrderNumber,
      'subStatus' => l10n.fieldSubStatus,
      _ => field,
    };

/// Champ modifiable d'une depense de caisse, tel que nomme dans `changes` (« A verifier »,
/// ADR 0011) ; champ inconnu : tel que recu.
String cashExpenseFieldLabel(AppLocalizations l10n, String field) =>
    switch (field) {
      'amount' => l10n.cashExpenseFormAmount,
      'date' => l10n.cashExpenseFormDate,
      'categoryId' => l10n.cashExpenseFormCategory,
      'tierId' || 'beneficiaryName' => l10n.cashExpenseFormBeneficiary,
      'note' => l10n.fieldNote,
      'noProofReasonCode' => l10n.cashExpenseFormNoProofReason,
      _ => field,
    };

/// Action d'une saisie `transition` de caisse refusee ou en conflit (« Votre action : ... »,
/// « A verifier »).
String cashConflictActionLabel(AppLocalizations l10n, String action) =>
    switch (action) {
      'cancel' => l10n.conflictActionCancel,
      'resubmit' => l10n.cashConflictActionResubmit,
      'move' => l10n.cashConflictActionMove,
      'confirm' => l10n.cashConflictActionConfirm,
      'dispute' => l10n.cashConflictActionDispute,
      'remove' => l10n.cashConflictActionRemovePhoto,
      _ => action,
    };

/// Pourquoi une livraison n'est pas rattachee a une demande (`unattachedReason`) ; valeur
/// inconnue : telle que recue.
String unattachedReasonLabel(AppLocalizations l10n, String value) =>
    switch (value) {
      'NoRequestChosen' => l10n.unattachedNoRequestChosen,
      'RequestNotOpen' => l10n.unattachedRequestNotOpen,
      'RequestMissing' => l10n.unattachedRequestMissing,
      _ => value,
    };

/// Statut d'une caisse (`cashBox.status`, ADR 0023, 0026).
String cashBoxStatusLabel(AppLocalizations l10n, String value) =>
    switch (value) {
      'Open' => l10n.cashBoxStatusOpen,
      'Closed' => l10n.cashBoxStatusClosed,
      _ => value,
    };

/// Alerte d'une caisse (`cashBox.marks`) ; valeur inconnue : masquee par l'appelant.
String? cashBoxMarkLabel(AppLocalizations l10n, String value) =>
    switch (value) {
      'Negative' => l10n.cashMarkNegative,
      'Overdraft' => l10n.cashMarkOverdraft,
      'LowBalance' => l10n.cashMarkLowBalance,
      'PendingConfirmation' => l10n.cashMarkPendingConfirmation,
      'HolderDisabled' => l10n.cashMarkHolderDisabled,
      _ => null,
    };

/// Alerte d'une depense de caisse ; valeur inconnue : masquee par l'appelant.
String? cashExpenseMarkLabel(AppLocalizations l10n, String value) =>
    switch (value) {
      'Overdraft' => l10n.cashMarkOverdraft,
      'LargeAmount' => l10n.cashExpenseMarkLargeAmount,
      'NoProof' => l10n.cashExpenseMarkNoProof,
      'PhotoPending' => l10n.cashExpenseMarkPhotoPending,
      'PossibleDuplicate' => l10n.cashExpenseMarkPossibleDuplicate,
      'Old' => l10n.cashExpenseMarkOld,
      _ => null,
    };

/// Statut d'une depense de caisse (`cashExpense.status`, ADR 0023, 0026).
String cashExpenseStatusLabel(AppLocalizations l10n, String value) =>
    switch (value) {
      'Submitted' => l10n.cashExpenseStatusSubmitted,
      'NeedsInfo' => l10n.cashExpenseStatusNeedsInfo,
      'Approved' => l10n.cashExpenseStatusApproved,
      'Rejected' => l10n.cashExpenseStatusRejected,
      'Cancelled' => l10n.cashExpenseStatusCancelled,
      _ => value,
    };

/// Genre d'une remise (`cashTransfer.kind`).
String cashTransferKindLabel(AppLocalizations l10n, String value) =>
    switch (value) {
      'Funding' => l10n.cashTransferKindFunding,
      'Return' => l10n.cashTransferKindReturn,
      _ => value,
    };

/// Statut d'une remise (`cashTransfer.status`).
String cashTransferStatusLabel(AppLocalizations l10n, String value) =>
    switch (value) {
      'AwaitingConfirmation' => l10n.cashTransferStatusAwaitingConfirmation,
      'Confirmed' => l10n.cashTransferStatusConfirmed,
      'Disputed' => l10n.cashTransferStatusDisputed,
      'Cancelled' => l10n.cashTransferStatusCancelled,
      _ => value,
    };

/// Mode de paiement d'une remise (`cashTransfer.paymentMode`).
String cashPaymentModeLabel(AppLocalizations l10n, String value) =>
    switch (value) {
      'Cash' => l10n.cashPaymentModeCash,
      'Cheque' => l10n.cashPaymentModeCheque,
      'BankTransfer' => l10n.cashPaymentModeBankTransfer,
      _ => value,
    };

/// Motif d'une depense sans justificatif, d'annulation ou de contestation (codes partages par
/// cas, ADR 0023, 0026) ; code inconnu : affiche tel quel.
String cashReasonLabel(AppLocalizations l10n, String code) => switch (code) {
  'Unjustified' => l10n.cashReasonUnjustified,
  'NotAllowed' => l10n.cashReasonNotAllowed,
  'VendorWithoutReceipt' => l10n.cashReasonVendorWithoutReceipt,
  'PrivateTransporter' => l10n.cashReasonPrivateTransporter,
  'ReceiptLost' => l10n.cashReasonReceiptLost,
  'PaidInHand' => l10n.cashReasonPaidInHand,
  'EntryError' => l10n.cashReasonEntryError,
  'Duplicate' => l10n.cashReasonDuplicate,
  'GoodsReturned' => l10n.cashReasonGoodsReturned,
  'WrongBox' => l10n.cashReasonWrongBox,
  'WrongAmount' => l10n.cashReasonWrongAmount,
  'NothingReceived' => l10n.cashReasonNothingReceived,
  'Other' => l10n.cashReasonOther,
  _ => code,
};
