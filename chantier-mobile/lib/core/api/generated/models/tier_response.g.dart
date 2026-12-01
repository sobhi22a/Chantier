// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tier_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_TierResponse _$TierResponseFromJson(Map<String, dynamic> json) =>
    _TierResponse(
      id: json['id'] as String,
      fullName: json['fullName'] as String,
      address: json['address'] as String?,
      wilaya: json['wilaya'] as String?,
      commune: json['commune'] as String?,
      note: json['note'] as String?,
      trades: (json['trades'] as List<dynamic>)
          .map((e) => TierTradeResponse.fromJson(e as Map<String, dynamic>))
          .toList(),
      isActive: json['isActive'] as bool,
      deactivatedAt: json['deactivatedAt'] == null
          ? null
          : DateTime.parse(json['deactivatedAt'] as String),
      version: json['version'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      createdByName: json['createdByName'] as String?,
      updatedAt: json['updatedAt'] == null
          ? null
          : DateTime.parse(json['updatedAt'] as String),
      updatedByName: json['updatedByName'] as String?,
      phone: json['phone'] as String?,
    );

Map<String, dynamic> _$TierResponseToJson(_TierResponse instance) =>
    <String, dynamic>{
      'id': instance.id,
      'fullName': instance.fullName,
      'address': instance.address,
      'wilaya': instance.wilaya,
      'commune': instance.commune,
      'note': instance.note,
      'trades': instance.trades,
      'isActive': instance.isActive,
      'deactivatedAt': instance.deactivatedAt?.toIso8601String(),
      'version': instance.version,
      'createdAt': instance.createdAt.toIso8601String(),
      'createdByName': instance.createdByName,
      'updatedAt': instance.updatedAt?.toIso8601String(),
      'updatedByName': instance.updatedByName,
      'phone': instance.phone,
    };
