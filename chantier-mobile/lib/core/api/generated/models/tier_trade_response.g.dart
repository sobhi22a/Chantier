// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tier_trade_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_TierTradeResponse _$TierTradeResponseFromJson(Map<String, dynamic> json) =>
    _TierTradeResponse(
      tradeId: json['tradeId'] as String,
      nameFr: json['nameFr'] as String,
      nameAr: json['nameAr'] as String?,
    );

Map<String, dynamic> _$TierTradeResponseToJson(_TierTradeResponse instance) =>
    <String, dynamic>{
      'tradeId': instance.tradeId,
      'nameFr': instance.nameFr,
      'nameAr': instance.nameAr,
    };
