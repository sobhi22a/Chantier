// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'payslip_line_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PayslipLineResponse _$PayslipLineResponseFromJson(Map<String, dynamic> json) =>
    _PayslipLineResponse(
      taskId: json['taskId'] as String,
      taskNumber: json['taskNumber'] as String,
      siteId: json['siteId'] as String,
      siteName: json['siteName'] as String,
      tradeNameFr: json['tradeNameFr'] as String,
      tradeNameAr: json['tradeNameAr'] as String?,
      quantity: Quantity.fromJson(json['quantity'] as Map<String, dynamic>),
      unitPrice: (json['unitPrice'] as num).toDouble(),
      progress: (json['progress'] as num).toInt(),
      percent: (json['percent'] as num).toInt(),
      amount: (json['amount'] as num).toDouble(),
      completedOn: json['completedOn'] == null
          ? null
          : DateTime.parse(json['completedOn'] as String),
    );

Map<String, dynamic> _$PayslipLineResponseToJson(
  _PayslipLineResponse instance,
) => <String, dynamic>{
  'taskId': instance.taskId,
  'taskNumber': instance.taskNumber,
  'siteId': instance.siteId,
  'siteName': instance.siteName,
  'tradeNameFr': instance.tradeNameFr,
  'tradeNameAr': instance.tradeNameAr,
  'quantity': instance.quantity,
  'unitPrice': instance.unitPrice,
  'progress': instance.progress,
  'percent': instance.percent,
  'amount': instance.amount,
  'completedOn': instance.completedOn?.toIso8601String(),
};
