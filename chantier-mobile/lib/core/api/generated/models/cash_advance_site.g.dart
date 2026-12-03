// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cash_advance_site.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CashAdvanceSite _$CashAdvanceSiteFromJson(Map<String, dynamic> json) =>
    _CashAdvanceSite(
      siteId: json['siteId'] as String,
      siteCode: json['siteCode'] as String,
      total: (json['total'] as num).toDouble(),
      rejectedTotal: (json['rejectedTotal'] as num).toDouble(),
    );

Map<String, dynamic> _$CashAdvanceSiteToJson(_CashAdvanceSite instance) =>
    <String, dynamic>{
      'siteId': instance.siteId,
      'siteCode': instance.siteCode,
      'total': instance.total,
      'rejectedTotal': instance.rejectedTotal,
    };
