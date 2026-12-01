// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'pay_payslip_request.freezed.dart';
part 'pay_payslip_request.g.dart';

/// Marquer une fiche payée.
@Freezed()
abstract class PayPayslipRequest with _$PayPayslipRequest {
  const factory PayPayslipRequest({
    /// Version lue : le montant payé est celui affiché.
    required String version,

    /// Date du paiement, jamais dans le futur.
    required DateTime? paidOn,
  }) = _PayPayslipRequest;

  factory PayPayslipRequest.fromJson(Map<String, Object?> json) =>
      _$PayPayslipRequestFromJson(json);
}
