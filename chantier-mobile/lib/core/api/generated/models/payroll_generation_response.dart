// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'payroll_skipped.dart';

part 'payroll_generation_response.freezed.dart';
part 'payroll_generation_response.g.dart';

/// Résultat de « fiches pour tous ».
@Freezed()
abstract class PayrollGenerationResponse with _$PayrollGenerationResponse {
  const factory PayrollGenerationResponse({
    required int createdCount,
    required List<PayrollSkipped> skipped,
  }) = _PayrollGenerationResponse;

  factory PayrollGenerationResponse.fromJson(Map<String, Object?> json) =>
      _$PayrollGenerationResponseFromJson(json);
}
