// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dispute_cash_funding_body.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_DisputeCashFundingBody _$DisputeCashFundingBodyFromJson(
  Map<String, dynamic> json,
) => _DisputeCashFundingBody(
  reasonCode: json['reasonCode'] as String,
  reasonNote: json['reasonNote'] as String?,
  receivedAmount: (json['receivedAmount'] as num?)?.toDouble(),
);

Map<String, dynamic> _$DisputeCashFundingBodyToJson(
  _DisputeCashFundingBody instance,
) => <String, dynamic>{
  'reasonCode': instance.reasonCode,
  'reasonNote': instance.reasonNote,
  'receivedAmount': instance.receivedAmount,
};
