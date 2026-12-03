// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cash_duplicate_check_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CashDuplicateCheckResponse _$CashDuplicateCheckResponseFromJson(
  Map<String, dynamic> json,
) => _CashDuplicateCheckResponse(
  duplicates: (json['duplicates'] as List<dynamic>)
      .map((e) => CashDuplicateItem.fromJson(e as Map<String, dynamic>))
      .toList(),
  advancesThisMonth: (json['advancesThisMonth'] as num?)?.toDouble(),
);

Map<String, dynamic> _$CashDuplicateCheckResponseToJson(
  _CashDuplicateCheckResponse instance,
) => <String, dynamic>{
  'duplicates': instance.duplicates,
  'advancesThisMonth': instance.advancesThisMonth,
};
