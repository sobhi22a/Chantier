// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'trade_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_TradeResponse _$TradeResponseFromJson(Map<String, dynamic> json) =>
    _TradeResponse(
      id: json['id'] as String,
      nameFr: json['nameFr'] as String,
      nameAr: json['nameAr'] as String?,
      isActive: json['isActive'] as bool,
      version: json['version'] as String,
    );

Map<String, dynamic> _$TradeResponseToJson(_TradeResponse instance) =>
    <String, dynamic>{
      'id': instance.id,
      'nameFr': instance.nameFr,
      'nameAr': instance.nameAr,
      'isActive': instance.isActive,
      'version': instance.version,
    };
