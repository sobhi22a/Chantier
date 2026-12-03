// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cash_eligible_holder.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CashEligibleHolder _$CashEligibleHolderFromJson(Map<String, dynamic> json) =>
    _CashEligibleHolder(
      userId: json['userId'] as String,
      fullName: json['fullName'] as String,
      sites: (json['sites'] as List<dynamic>)
          .map((e) => CashSiteRef.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$CashEligibleHolderToJson(_CashEligibleHolder instance) =>
    <String, dynamic>{
      'userId': instance.userId,
      'fullName': instance.fullName,
      'sites': instance.sites,
    };
