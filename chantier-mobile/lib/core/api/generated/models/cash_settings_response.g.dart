// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cash_settings_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CashSettingsResponse _$CashSettingsResponseFromJson(
  Map<String, dynamic> json,
) => _CashSettingsResponse(
  openingEnabled: json['openingEnabled'] as bool,
  oldExpenseDays: (json['oldExpenseDays'] as num).toInt(),
  largeAmountThreshold: (json['largeAmountThreshold'] as num?)?.toDouble(),
  maxPhotosPerExpense: (json['maxPhotosPerExpense'] as num).toInt(),
  maxPhotoBytes: (json['maxPhotoBytes'] as num).toInt(),
  noteMaxLength: (json['noteMaxLength'] as num).toInt(),
  beneficiaryMaxLength: (json['beneficiaryMaxLength'] as num).toInt(),
  referenceMaxLength: (json['referenceMaxLength'] as num).toInt(),
  reasons: CashReasonsResponse.fromJson(
    json['reasons'] as Map<String, dynamic>,
  ),
);

Map<String, dynamic> _$CashSettingsResponseToJson(
  _CashSettingsResponse instance,
) => <String, dynamic>{
  'openingEnabled': instance.openingEnabled,
  'oldExpenseDays': instance.oldExpenseDays,
  'largeAmountThreshold': instance.largeAmountThreshold,
  'maxPhotosPerExpense': instance.maxPhotosPerExpense,
  'maxPhotoBytes': instance.maxPhotoBytes,
  'noteMaxLength': instance.noteMaxLength,
  'beneficiaryMaxLength': instance.beneficiaryMaxLength,
  'referenceMaxLength': instance.referenceMaxLength,
  'reasons': instance.reasons,
};
