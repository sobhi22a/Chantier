// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'update_cash_threshold_request.freezed.dart';
part 'update_cash_threshold_request.g.dart';

/// Seuil « solde bas » d'une caisse.
@Freezed()
abstract class UpdateCashThresholdRequest with _$UpdateCashThresholdRequest {
  const factory UpdateCashThresholdRequest({
    /// Version de la caisse lue.
    required String version,

    /// `null` retire le seuil.
    double? lowBalanceThreshold,
  }) = _UpdateCashThresholdRequest;

  factory UpdateCashThresholdRequest.fromJson(Map<String, Object?> json) =>
      _$UpdateCashThresholdRequestFromJson(json);
}
