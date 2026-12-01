// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'tier_trade_response.freezed.dart';
part 'tier_trade_response.g.dart';

/// Métier d'une personne.
@Freezed()
abstract class TierTradeResponse with _$TierTradeResponse {
  const factory TierTradeResponse({
    required String tradeId,
    required String nameFr,
    required String? nameAr,
  }) = _TierTradeResponse;

  factory TierTradeResponse.fromJson(Map<String, Object?> json) =>
      _$TierTradeResponseFromJson(json);
}
