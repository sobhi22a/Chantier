// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'payslip_response.dart';

part 'items_response_of_payslip_response.freezed.dart';
part 'items_response_of_payslip_response.g.dart';

/// Liste sans pagination (petite liste bornee, par exemple les personnes affectees a un chantier).
@Freezed()
abstract class ItemsResponseOfPayslipResponse
    with _$ItemsResponseOfPayslipResponse {
  const factory ItemsResponseOfPayslipResponse({
    required List<PayslipResponse> items,
  }) = _ItemsResponseOfPayslipResponse;

  factory ItemsResponseOfPayslipResponse.fromJson(Map<String, Object?> json) =>
      _$ItemsResponseOfPayslipResponseFromJson(json);
}
