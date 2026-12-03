// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'cash_advance_person.dart';

part 'cash_advances_response.freezed.dart';
part 'cash_advances_response.g.dart';

/// Avances d'un mois, par personne : `total` hors depenses annulees et rejetees, `rejectedTotal` a part.
@Freezed()
abstract class CashAdvancesResponse with _$CashAdvancesResponse {
  const factory CashAdvancesResponse({
    required String month,
    required double total,
    required double rejectedTotal,
    required List<CashAdvancePerson> items,
  }) = _CashAdvancesResponse;

  factory CashAdvancesResponse.fromJson(Map<String, Object?> json) =>
      _$CashAdvancesResponseFromJson(json);
}
