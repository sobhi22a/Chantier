// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_cash_category_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CreateCashCategoryRequest _$CreateCashCategoryRequestFromJson(
  Map<String, dynamic> json,
) => _CreateCashCategoryRequest(
  nameFr: json['nameFr'] as String,
  nameAr: json['nameAr'] as String?,
  requiresPerson: json['requiresPerson'] as bool?,
  requiresNote: json['requiresNote'] as bool?,
  sortOrder: (json['sortOrder'] as num?)?.toInt(),
);

Map<String, dynamic> _$CreateCashCategoryRequestToJson(
  _CreateCashCategoryRequest instance,
) => <String, dynamic>{
  'nameFr': instance.nameFr,
  'nameAr': instance.nameAr,
  'requiresPerson': instance.requiresPerson,
  'requiresNote': instance.requiresNote,
  'sortOrder': instance.sortOrder,
};
