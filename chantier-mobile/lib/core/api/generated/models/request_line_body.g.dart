// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'request_line_body.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_RequestLineBody _$RequestLineBodyFromJson(Map<String, dynamic> json) =>
    _RequestLineBody(
      quantity: json['quantity'] == null
          ? null
          : QuantityBody.fromJson(json['quantity'] as Map<String, dynamic>),
      productId: json['productId'] as String?,
      freeProductName: json['freeProductName'] as String?,
      zoneId: json['zoneId'] as String?,
      neededBy: json['neededBy'] == null
          ? null
          : DateTime.parse(json['neededBy'] as String),
      priority: json['priority'] == null
          ? null
          : Priority.fromJson(json['priority'] as String),
      note: json['note'] as String?,
    );

Map<String, dynamic> _$RequestLineBodyToJson(_RequestLineBody instance) =>
    <String, dynamic>{
      'quantity': instance.quantity,
      'productId': instance.productId,
      'freeProductName': instance.freeProductName,
      'zoneId': instance.zoneId,
      'neededBy': instance.neededBy?.toIso8601String(),
      'priority': instance.priority,
      'note': instance.note,
    };
