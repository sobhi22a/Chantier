// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'update_room_type_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_UpdateRoomTypeRequest _$UpdateRoomTypeRequestFromJson(
  Map<String, dynamic> json,
) => _UpdateRoomTypeRequest(
  version: json['version'] as String,
  nameFr: json['nameFr'] as String,
  nameAr: json['nameAr'] as String?,
);

Map<String, dynamic> _$UpdateRoomTypeRequestToJson(
  _UpdateRoomTypeRequest instance,
) => <String, dynamic>{
  'version': instance.version,
  'nameFr': instance.nameFr,
  'nameAr': instance.nameAr,
};
