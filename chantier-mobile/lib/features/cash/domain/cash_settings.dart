import 'dart:convert';

import 'package:decimal/decimal.dart';
import 'package:equatable/equatable.dart';

/// Reglages de la caisse lus sur `GET /settings/cash` a chaque synchronisation et gardes en base
/// (`app_settings`) pour le hors ligne, sur le modele de `MaterialSettings` : « parametrer plutot
/// que coder en dur » (ADR 0023, 0026). Valeurs par defaut = celles du serveur ; elles ne servent
/// qu'avant la premiere synchronisation reussie.
class CashSettings extends Equatable {
  const CashSettings({
    this.oldExpenseDays = 7,
    this.largeAmountThreshold,
    this.maxPhotosPerExpense = 5,
    this.maxPhotoBytes = 5242880,
    this.noteMaxLength = 500,
    this.beneficiaryMaxLength = 120,
    this.referenceMaxLength = 50,
    this.reasons = defaultReasons,
  });

  /// Cle de `app_settings`.
  static const String storageKey = 'cash';

  static const Map<String, List<String>> defaultReasons = {
    'noProof': [
      'VendorWithoutReceipt',
      'PrivateTransporter',
      'ReceiptLost',
      'PaidInHand',
      'Other',
    ],
    'expenseCancellation': [
      'EntryError',
      'Duplicate',
      'GoodsReturned',
      'WrongBox',
      'Other',
    ],
    'fundingDispute': ['WrongAmount', 'NothingReceived', 'WrongBox', 'Other'],
  };

  final int oldExpenseDays;

  /// A partir de ce montant, une depense est marquee « gros montant » ; `null` : aucune marque.
  final Decimal? largeAmountThreshold;
  final int maxPhotosPerExpense;
  final int maxPhotoBytes;
  final int noteMaxLength;
  final int beneficiaryMaxLength;
  final int referenceMaxLength;

  /// Listes de motifs par cas (`noProof`, `expenseCancellation`, `fundingDispute`). Codes
  /// ouverts : un code inconnu est affiche tel quel.
  final Map<String, List<String>> reasons;

  factory CashSettings.fromJson(Map<String, Object?> json) {
    int intOf(String key, int fallback) {
      final value = json[key];
      return value is int ? value : fallback;
    }

    Decimal? threshold;
    final rawThreshold = json['largeAmountThreshold'];
    if (rawThreshold is num || rawThreshold is String) {
      threshold = Decimal.tryParse(rawThreshold.toString());
    }

    final parsedReasons = <String, List<String>>{...defaultReasons};
    final rawReasons = json['reasons'];
    if (rawReasons is Map<String, Object?>) {
      const keys = {
        'noProof': 'noProof',
        'expenseCancellation': 'expenseCancellation',
        'fundingDispute': 'fundingDispute',
      };
      for (final entry in keys.entries) {
        final list = rawReasons[entry.key];
        if (list is List && list.every((e) => e is String)) {
          parsedReasons[entry.value] = List<String>.unmodifiable(list.cast());
        }
      }
    }

    return CashSettings(
      oldExpenseDays: intOf('oldExpenseDays', 7),
      largeAmountThreshold: threshold,
      maxPhotosPerExpense: intOf('maxPhotosPerExpense', 5),
      maxPhotoBytes: intOf('maxPhotoBytes', 5242880),
      noteMaxLength: intOf('noteMaxLength', 500),
      beneficiaryMaxLength: intOf('beneficiaryMaxLength', 120),
      referenceMaxLength: intOf('referenceMaxLength', 50),
      reasons: Map<String, List<String>>.unmodifiable(parsedReasons),
    );
  }

  String toStorage() => jsonEncode({
    'oldExpenseDays': oldExpenseDays,
    'largeAmountThreshold': largeAmountThreshold?.toString(),
    'maxPhotosPerExpense': maxPhotosPerExpense,
    'maxPhotoBytes': maxPhotoBytes,
    'noteMaxLength': noteMaxLength,
    'beneficiaryMaxLength': beneficiaryMaxLength,
    'referenceMaxLength': referenceMaxLength,
    'reasons': reasons,
  });

  factory CashSettings.fromStorage(String? text) {
    if (text == null) return const CashSettings();
    try {
      final decoded = jsonDecode(text);
      if (decoded is! Map<String, Object?>) return const CashSettings();
      return CashSettings.fromJson(decoded);
    } on FormatException {
      return const CashSettings();
    }
  }

  @override
  List<Object?> get props => [
    oldExpenseDays,
    largeAmountThreshold,
    maxPhotosPerExpense,
    maxPhotoBytes,
    noteMaxLength,
    beneficiaryMaxLength,
    referenceMaxLength,
    reasons,
  ];
}
