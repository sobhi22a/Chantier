// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'cash_reasons_response.dart';

part 'cash_settings_response.freezed.dart';
part 'cash_settings_response.g.dart';

@Freezed()
abstract class CashSettingsResponse with _$CashSettingsResponse {
  const factory CashSettingsResponse({
    required bool openingEnabled,
    required int oldExpenseDays,
    required double? largeAmountThreshold,
    required int maxPhotosPerExpense,
    required int maxPhotoBytes,
    required int noteMaxLength,
    required int beneficiaryMaxLength,
    required int referenceMaxLength,
    required CashReasonsResponse reasons,
  }) = _CashSettingsResponse;

  factory CashSettingsResponse.fromJson(Map<String, Object?> json) =>
      _$CashSettingsResponseFromJson(json);
}
