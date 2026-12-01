// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'work_report_line.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_WorkReportLine _$WorkReportLineFromJson(Map<String, dynamic> json) =>
    _WorkReportLine(
      tradeId: json['tradeId'] as String,
      tradeNameFr: json['tradeNameFr'] as String,
      tradeNameAr: json['tradeNameAr'] as String?,
      quantity: Quantity.fromJson(json['quantity'] as Map<String, dynamic>),
      acceptedQuantity: Quantity.fromJson(
        json['acceptedQuantity'] as Map<String, dynamic>,
      ),
      taskCount: (json['taskCount'] as num).toInt(),
      zoneCount: (json['zoneCount'] as num).toInt(),
    );

Map<String, dynamic> _$WorkReportLineToJson(_WorkReportLine instance) =>
    <String, dynamic>{
      'tradeId': instance.tradeId,
      'tradeNameFr': instance.tradeNameFr,
      'tradeNameAr': instance.tradeNameAr,
      'quantity': instance.quantity,
      'acceptedQuantity': instance.acceptedQuantity,
      'taskCount': instance.taskCount,
      'zoneCount': instance.zoneCount,
    };
