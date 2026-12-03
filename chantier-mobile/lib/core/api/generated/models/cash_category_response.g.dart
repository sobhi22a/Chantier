// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cash_category_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CashCategoryResponse _$CashCategoryResponseFromJson(
  Map<String, dynamic> json,
) => _CashCategoryResponse(
  id: json['id'] as String,
  nameFr: json['nameFr'] as String,
  nameAr: json['nameAr'] as String?,
  requiresPerson: json['requiresPerson'] as bool,
  requiresNote: json['requiresNote'] as bool,
  systemCode: json['systemCode'] as String?,
  sortOrder: (json['sortOrder'] as num).toInt(),
  isActive: json['isActive'] as bool,
  version: json['version'] as String,
);

Map<String, dynamic> _$CashCategoryResponseToJson(
  _CashCategoryResponse instance,
) => <String, dynamic>{
  'id': instance.id,
  'nameFr': instance.nameFr,
  'nameAr': instance.nameAr,
  'requiresPerson': instance.requiresPerson,
  'requiresNote': instance.requiresNote,
  'systemCode': instance.systemCode,
  'sortOrder': instance.sortOrder,
  'isActive': instance.isActive,
  'version': instance.version,
};
