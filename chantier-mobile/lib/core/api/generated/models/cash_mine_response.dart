// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'cash_box_response.dart';

part 'cash_mine_response.freezed.dart';
part 'cash_mine_response.g.dart';

/// Mes caisses ; `totalBalance` = somme des soldes des caisses ouvertes (information : on ne depense jamais « sur le total »).
@Freezed()
abstract class CashMineResponse with _$CashMineResponse {
  const factory CashMineResponse({
    required List<CashBoxResponse> items,
    required double totalBalance,
  }) = _CashMineResponse;

  factory CashMineResponse.fromJson(Map<String, Object?> json) =>
      _$CashMineResponseFromJson(json);
}
