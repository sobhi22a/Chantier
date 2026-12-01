// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'update_tier_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_UpdateTierRequest _$UpdateTierRequestFromJson(Map<String, dynamic> json) =>
    _UpdateTierRequest(
      version: json['version'] as String,
      fullName: json['fullName'] as String,
      tradeIds: (json['tradeIds'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      phone: json['phone'] as String?,
      wilaya: json['wilaya'] as String?,
      commune: json['commune'] as String?,
      address: json['address'] as String?,
      note: json['note'] as String?,
    );

Map<String, dynamic> _$UpdateTierRequestToJson(_UpdateTierRequest instance) =>
    <String, dynamic>{
      'version': instance.version,
      'fullName': instance.fullName,
      'tradeIds': instance.tradeIds,
      'phone': instance.phone,
      'wilaya': instance.wilaya,
      'commune': instance.commune,
      'address': instance.address,
      'note': instance.note,
    };
