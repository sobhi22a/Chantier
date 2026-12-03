// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cash_dispute_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CashDisputeResponse _$CashDisputeResponseFromJson(Map<String, dynamic> json) =>
    _CashDisputeResponse(
      reasonCode: json['reasonCode'] as String,
      note: json['note'] as String?,
      receivedAmount: (json['receivedAmount'] as num?)?.toDouble(),
      byName: json['byName'] as String?,
      at: DateTime.parse(json['at'] as String),
    );

Map<String, dynamic> _$CashDisputeResponseToJson(
  _CashDisputeResponse instance,
) => <String, dynamic>{
  'reasonCode': instance.reasonCode,
  'note': instance.note,
  'receivedAmount': instance.receivedAmount,
  'byName': instance.byName,
  'at': instance.at.toIso8601String(),
};
