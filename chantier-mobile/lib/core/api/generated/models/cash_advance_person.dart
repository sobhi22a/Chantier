// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'cash_advance_site.dart';

part 'cash_advance_person.freezed.dart';
part 'cash_advance_person.g.dart';

@Freezed()
abstract class CashAdvancePerson with _$CashAdvancePerson {
  const factory CashAdvancePerson({
    required String tierId,
    required String fullName,
    required double total,
    required double rejectedTotal,
    required List<CashAdvanceSite> sites,
  }) = _CashAdvancePerson;

  factory CashAdvancePerson.fromJson(Map<String, Object?> json) =>
      _$CashAdvancePersonFromJson(json);
}
