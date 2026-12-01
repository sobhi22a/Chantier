// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'items_response_of_trade_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ItemsResponseOfTradeResponse _$ItemsResponseOfTradeResponseFromJson(
  Map<String, dynamic> json,
) => _ItemsResponseOfTradeResponse(
  items: (json['items'] as List<dynamic>)
      .map((e) => TradeResponse.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$ItemsResponseOfTradeResponseToJson(
  _ItemsResponseOfTradeResponse instance,
) => <String, dynamic>{'items': instance.items};
