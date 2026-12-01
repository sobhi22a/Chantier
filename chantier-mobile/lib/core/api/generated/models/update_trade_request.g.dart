// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'update_trade_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_UpdateTradeRequest _$UpdateTradeRequestFromJson(Map<String, dynamic> json) =>
    _UpdateTradeRequest(
      version: json['version'] as String,
      nameFr: json['nameFr'] as String,
      nameAr: json['nameAr'] as String?,
    );

Map<String, dynamic> _$UpdateTradeRequestToJson(_UpdateTradeRequest instance) =>
    <String, dynamic>{
      'version': instance.version,
      'nameFr': instance.nameFr,
      'nameAr': instance.nameAr,
    };
