// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'cash_eligible_holder.dart';

part 'cash_eligible_holders_response.freezed.dart';
part 'cash_eligible_holders_response.g.dart';

@Freezed()
abstract class CashEligibleHoldersResponse with _$CashEligibleHoldersResponse {
  const factory CashEligibleHoldersResponse({
    required List<CashEligibleHolder> items,
  }) = _CashEligibleHoldersResponse;

  factory CashEligibleHoldersResponse.fromJson(Map<String, Object?> json) =>
      _$CashEligibleHoldersResponseFromJson(json);
}
