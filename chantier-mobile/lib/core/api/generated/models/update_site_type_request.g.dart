// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'update_site_type_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_UpdateSiteTypeRequest _$UpdateSiteTypeRequestFromJson(
  Map<String, dynamic> json,
) => _UpdateSiteTypeRequest(
  version: json['version'] as String,
  nameFr: json['nameFr'] as String,
  nameAr: json['nameAr'] as String?,
);

Map<String, dynamic> _$UpdateSiteTypeRequestToJson(
  _UpdateSiteTypeRequest instance,
) => <String, dynamic>{
  'version': instance.version,
  'nameFr': instance.nameFr,
  'nameAr': instance.nameAr,
};
