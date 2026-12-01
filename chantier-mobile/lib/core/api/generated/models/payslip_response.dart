// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'pay_mode.dart';
import 'payslip_line_response.dart';

part 'payslip_response.freezed.dart';
part 'payslip_response.g.dart';

/// Fiche de paie d'un mois.
@Freezed()
abstract class PayslipResponse with _$PayslipResponse {
  const factory PayslipResponse({
    required String id,
    required String tierId,
    required String fullName,

    /// Mois payé (`AAAA-MM`).
    required String month,
    required PayMode mode,
    required double baseSalary,
    required double absenceDays,
    required double absenceAmount,
    required double taskAmount,
    required double bonus,
    required double deduction,
    required double netAmount,
    required String? note,
    required bool isPaid,
    required DateTime? paidOn,
    required String? paidByName,
    required List<PayslipLineResponse> lines,
    required String version,
    required DateTime createdAt,
    required String? createdByName,
    required DateTime? updatedAt,
    required String? updatedByName,
  }) = _PayslipResponse;

  factory PayslipResponse.fromJson(Map<String, Object?> json) =>
      _$PayslipResponseFromJson(json);
}
