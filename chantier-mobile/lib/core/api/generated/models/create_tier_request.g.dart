// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_tier_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CreateTierRequest _$CreateTierRequestFromJson(Map<String, dynamic> json) =>
    _CreateTierRequest(
      fullName: json['fullName'] as String,
      tradeIds: (json['tradeIds'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      clientId: json['clientId'] as String?,
      phone: json['phone'] as String?,
      wilaya: json['wilaya'] as String?,
      commune: json['commune'] as String?,
      address: json['address'] as String?,
      note: json['note'] as String?,
    );

Map<String, dynamic> _$CreateTierRequestToJson(_CreateTierRequest instance) =>
    <String, dynamic>{
      'fullName': instance.fullName,
      'tradeIds': instance.tradeIds,
      'clientId': instance.clientId,
      'phone': instance.phone,
      'wilaya': instance.wilaya,
      'commune': instance.commune,
      'address': instance.address,
      'note': instance.note,
    };
