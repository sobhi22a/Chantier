// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'observed_cash_return_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ObservedCashReturnRequest _$ObservedCashReturnRequestFromJson(
  Map<String, dynamic> json,
) => _ObservedCashReturnRequest(
  reasonNote: json['reasonNote'] as String,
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

Map<String, dynamic> _$ObservedCashReturnRequestToJson(
  _ObservedCashReturnRequest instance,
) => <String, dynamic>{
  'reasonNote': instance.reasonNote,
  'clientId': instance.clientId,
  'amount': instance.amount,
  'paymentMode': instance.paymentMode,
  'date': instance.date?.toIso8601String(),
  'clientCreatedAt': instance.clientCreatedAt?.toIso8601String(),
  'reference': instance.reference,
  'note': instance.note,
};
