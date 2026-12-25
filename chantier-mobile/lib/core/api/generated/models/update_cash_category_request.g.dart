// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'update_cash_category_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_UpdateCashCategoryRequest _$UpdateCashCategoryRequestFromJson(
  Map<String, dynamic> json,
) => _UpdateCashCategoryRequest(
  version: json['version'] as String,
  nameFr: json['nameFr'] as String,
  nameAr: json['nameAr'] as String?,
  requiresPerson: json['requiresPerson'] as bool?,
  requiresNote: json['requiresNote'] as bool?,
  sortOrder: (json['sortOrder'] as num?)?.toInt(),
);

Map<String, dynamic> _$UpdateCashCategoryRequestToJson(
  _UpdateCashCategoryRequest instance,
) => <String, dynamic>{
  'version': instance.version,
  'nameFr': instance.nameFr,
  'nameAr': instance.nameAr,
  'requiresPerson': instance.requiresPerson,
  'requiresNote': instance.requiresNote,
  'sortOrder': instance.sortOrder,
};
