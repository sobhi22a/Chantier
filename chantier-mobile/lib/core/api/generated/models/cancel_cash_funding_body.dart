// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'cancel_cash_funding_body.freezed.dart';
part 'cancel_cash_funding_body.g.dart';

/// Annulation d'une alimentation non confirmée par la direction.
@Freezed()
abstract class CancelCashFundingBody with _$CancelCashFundingBody {
  const factory CancelCashFundingBody({required String reasonNote}) =
      _CancelCashFundingBody;

  factory CancelCashFundingBody.fromJson(Map<String, Object?> json) =>
      _$CancelCashFundingBodyFromJson(json);
}
