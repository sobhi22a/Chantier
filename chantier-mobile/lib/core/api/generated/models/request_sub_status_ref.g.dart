// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'request_sub_status_ref.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_RequestSubStatusRef _$RequestSubStatusRefFromJson(Map<String, dynamic> json) =>
    _RequestSubStatusRef(
      id: json['id'] as String,
      nameFr: json['nameFr'] as String,
      nameAr: json['nameAr'] as String?,
      color: json['color'] as String,
    );

Map<String, dynamic> _$RequestSubStatusRefToJson(
  _RequestSubStatusRef instance,
) => <String, dynamic>{
  'id': instance.id,
  'nameFr': instance.nameFr,
  'nameAr': instance.nameAr,
  'color': instance.color,
};
