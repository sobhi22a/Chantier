// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'cash_holder_response.dart';
import 'cash_holder_totals.dart';

part 'cash_holders_response.freezed.dart';
part 'cash_holders_response.g.dart';

/// `totals` porte sur tout le filtre, pas sur la page.
@Freezed()
abstract class CashHoldersResponse with _$CashHoldersResponse {
  const factory CashHoldersResponse({
    required List<CashHolderResponse> items,
    required int page,
    required int pageSize,
    required int totalCount,
    required CashHolderTotals totals,
  }) = _CashHoldersResponse;

  factory CashHoldersResponse.fromJson(Map<String, Object?> json) =>
      _$CashHoldersResponseFromJson(json);
}
