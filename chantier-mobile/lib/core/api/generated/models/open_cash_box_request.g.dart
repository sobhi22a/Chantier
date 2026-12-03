// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'open_cash_box_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_OpenCashBoxRequest _$OpenCashBoxRequestFromJson(Map<String, dynamic> json) =>
    _OpenCashBoxRequest(
      holderUserId: json['holderUserId'] as String,
      siteId: json['siteId'] as String,
      clientId: json['clientId'] as String,
      amount: (json['amount'] as num).toDouble(),
      paymentMode: json['paymentMode'] == null
          ? null
          : PaymentMode.fromJson(json['paymentMode'] as String),
      date: json['date'] == null
          ? null
          : DateTime.parse(json['date'] as String),
      lowBalanceThreshold: (json['lowBalanceThreshold'] as num?)?.toDouble(),
      clientCreatedAt: json['clientCreatedAt'] == null
          ? null
          : DateTime.parse(json['clientCreatedAt'] as String),
      reference: json['reference'] as String?,
      note: json['note'] as String?,
    );

Map<String, dynamic> _$OpenCashBoxRequestToJson(_OpenCashBoxRequest instance) =>
    <String, dynamic>{
      'holderUserId': instance.holderUserId,
      'siteId': instance.siteId,
      'clientId': instance.clientId,
      'amount': instance.amount,
      'paymentMode': instance.paymentMode,
      'date': instance.date?.toIso8601String(),
      'lowBalanceThreshold': instance.lowBalanceThreshold,
      'clientCreatedAt': instance.clientCreatedAt?.toIso8601String(),
      'reference': instance.reference,
      'note': instance.note,
    };
