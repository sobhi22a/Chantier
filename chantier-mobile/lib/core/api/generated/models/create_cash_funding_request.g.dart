// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_cash_funding_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CreateCashFundingRequest _$CreateCashFundingRequestFromJson(
  Map<String, dynamic> json,
) => _CreateCashFundingRequest(
  clientId: json['clientId'] as String,
  amount: (json['amount'] as num).toDouble(),
  paymentMode: json['paymentMode'] == null
      ? null
      : PaymentMode.fromJson(json['paymentMode'] as String),
  date: json['date'] == null ? null : DateTime.parse(json['date'] as String),
  clientCreatedAt: json['clientCreatedAt'] == null
      ? null
      : DateTime.parse(json['clientCreatedAt'] as String),
  reference: json['reference'] as String?,
  note: json['note'] as String?,
);

Map<String, dynamic> _$CreateCashFundingRequestToJson(
  _CreateCashFundingRequest instance,
) => <String, dynamic>{
  'clientId': instance.clientId,
  'amount': instance.amount,
  'paymentMode': instance.paymentMode,
  'date': instance.date?.toIso8601String(),
  'clientCreatedAt': instance.clientCreatedAt?.toIso8601String(),
  'reference': instance.reference,
  'note': instance.note,
};
