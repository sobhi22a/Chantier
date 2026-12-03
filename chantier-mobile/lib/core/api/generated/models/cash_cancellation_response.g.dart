// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cash_cancellation_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CashCancellationResponse _$CashCancellationResponseFromJson(
  Map<String, dynamic> json,
) => _CashCancellationResponse(
  reasonCode: json['reasonCode'] as String?,
  note: json['note'] as String?,
  byName: json['byName'] as String?,
  at: DateTime.parse(json['at'] as String),
);

Map<String, dynamic> _$CashCancellationResponseToJson(
  _CashCancellationResponse instance,
) => <String, dynamic>{
  'reasonCode': instance.reasonCode,
  'note': instance.note,
  'byName': instance.byName,
  'at': instance.at.toIso8601String(),
};
