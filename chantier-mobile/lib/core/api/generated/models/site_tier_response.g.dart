// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'site_tier_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_SiteTierResponse _$SiteTierResponseFromJson(Map<String, dynamic> json) =>
    _SiteTierResponse(
      tierId: json['tierId'] as String,
      fullName: json['fullName'] as String,
      trades: (json['trades'] as List<dynamic>)
          .map((e) => TierTradeResponse.fromJson(e as Map<String, dynamic>))
          .toList(),
      isActive: json['isActive'] as bool,
      assignedAt: DateTime.parse(json['assignedAt'] as String),
      phone: json['phone'] as String?,
    );

Map<String, dynamic> _$SiteTierResponseToJson(_SiteTierResponse instance) =>
    <String, dynamic>{
      'tierId': instance.tierId,
      'fullName': instance.fullName,
      'trades': instance.trades,
      'isActive': instance.isActive,
      'assignedAt': instance.assignedAt.toIso8601String(),
      'phone': instance.phone,
    };
