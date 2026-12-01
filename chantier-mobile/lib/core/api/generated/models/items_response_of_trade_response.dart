// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'trade_response.dart';

part 'items_response_of_trade_response.freezed.dart';
part 'items_response_of_trade_response.g.dart';

/// Liste sans pagination (petite liste bornee, par exemple les personnes affectees a un chantier).
@Freezed()
abstract class ItemsResponseOfTradeResponse
    with _$ItemsResponseOfTradeResponse {
  const factory ItemsResponseOfTradeResponse({
    required List<TradeResponse> items,
  }) = _ItemsResponseOfTradeResponse;

  factory ItemsResponseOfTradeResponse.fromJson(Map<String, Object?> json) =>
      _$ItemsResponseOfTradeResponseFromJson(json);
}
