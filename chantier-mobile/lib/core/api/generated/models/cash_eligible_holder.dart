// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'cash_site_ref.dart';

part 'cash_eligible_holder.freezed.dart';
part 'cash_eligible_holder.g.dart';

/// Chef a qui une caisse peut etre ouverte, avec ses chantiers sans caisse ouverte.
@Freezed()
abstract class CashEligibleHolder with _$CashEligibleHolder {
  const factory CashEligibleHolder({
    required String userId,
    required String fullName,
    required List<CashSiteRef> sites,
  }) = _CashEligibleHolder;

  factory CashEligibleHolder.fromJson(Map<String, Object?> json) =>
      _$CashEligibleHolderFromJson(json);
}
