// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'payroll_bonus_response.freezed.dart';
part 'payroll_bonus_response.g.dart';

/// Résultat de « prime pour tous ».
@Freezed()
abstract class PayrollBonusResponse with _$PayrollBonusResponse {
  const factory PayrollBonusResponse({required int updatedCount}) =
      _PayrollBonusResponse;

  factory PayrollBonusResponse.fromJson(Map<String, Object?> json) =>
      _$PayrollBonusResponseFromJson(json);
}
