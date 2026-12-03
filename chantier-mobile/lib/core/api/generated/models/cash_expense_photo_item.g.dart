// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cash_expense_photo_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CashExpensePhotoItem _$CashExpensePhotoItemFromJson(
  Map<String, dynamic> json,
) => _CashExpensePhotoItem(
  id: json['id'] as String,
  contentStatus: PhotoContentStatus.fromJson(json['contentStatus'] as String),
  sizeBytes: (json['sizeBytes'] as num).toInt(),
  takenAt: DateTime.parse(json['takenAt'] as String),
  createdAt: DateTime.parse(json['createdAt'] as String),
  createdByName: json['createdByName'] as String?,
);

Map<String, dynamic> _$CashExpensePhotoItemToJson(
  _CashExpensePhotoItem instance,
) => <String, dynamic>{
  'id': instance.id,
  'contentStatus': instance.contentStatus,
  'sizeBytes': instance.sizeBytes,
  'takenAt': instance.takenAt.toIso8601String(),
  'createdAt': instance.createdAt.toIso8601String(),
  'createdByName': instance.createdByName,
};
