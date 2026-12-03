// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'dispute_cash_funding_body.freezed.dart';
part 'dispute_cash_funding_body.g.dart';

/// Contestation d'une alimentation par le chef.
@Freezed()
abstract class DisputeCashFundingBody with _$DisputeCashFundingBody {
  const factory DisputeCashFundingBody({
    /// Motif de la liste `fundingDispute` de `GET /settings/cash`.
    required String reasonCode,

    /// Obligatoire avec le motif `Other`.
    String? reasonNote,

    /// Montant réellement reçu, obligatoire avec le motif `WrongAmount` (ignoré sinon).
    double? receivedAmount,
  }) = _DisputeCashFundingBody;

  factory DisputeCashFundingBody.fromJson(Map<String, Object?> json) =>
      _$DisputeCashFundingBodyFromJson(json);
}
