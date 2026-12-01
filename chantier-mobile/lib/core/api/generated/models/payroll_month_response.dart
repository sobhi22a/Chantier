// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'payroll_row.dart';

part 'payroll_month_response.freezed.dart';
part 'payroll_month_response.g.dart';

/// Paie d'un mois : totaux des fiches des personnes listées, en DZD.
@Freezed()
abstract class PayrollMonthResponse with _$PayrollMonthResponse {
  const factory PayrollMonthResponse({
    required String month,
    required double total,
    required double paid,
    required double remaining,

    /// Fiches non payées du mois, toutes personnes confondues (celles qu'une prime touche).
    required int unpaidCount,
    required List<PayrollRow> rows,
  }) = _PayrollMonthResponse;

  factory PayrollMonthResponse.fromJson(Map<String, Object?> json) =>
      _$PayrollMonthResponseFromJson(json);
}
