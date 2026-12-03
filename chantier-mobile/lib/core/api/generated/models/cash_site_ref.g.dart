// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cash_site_ref.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CashSiteRef _$CashSiteRefFromJson(Map<String, dynamic> json) => _CashSiteRef(
  siteId: json['siteId'] as String,
  code: json['code'] as String,
  name: json['name'] as String,
  nameAr: json['nameAr'] as String?,
);

Map<String, dynamic> _$CashSiteRefToJson(_CashSiteRef instance) =>
    <String, dynamic>{
      'siteId': instance.siteId,
      'code': instance.code,
      'name': instance.name,
      'nameAr': instance.nameAr,
    };
