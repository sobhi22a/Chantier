// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'generate_payroll_request.freezed.dart';
part 'generate_payroll_request.g.dart';

/// Établir les fiches de toutes les personnes réglées qui n'en ont pas.
@Freezed()
abstract class GeneratePayrollRequest with _$GeneratePayrollRequest {
  const factory GeneratePayrollRequest({
    /// Mois (`AAAA-MM`).
    required String month,
  }) = _GeneratePayrollRequest;

  factory GeneratePayrollRequest.fromJson(Map<String, Object?> json) =>
      _$GeneratePayrollRequestFromJson(json);
}
