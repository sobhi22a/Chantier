// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'work_report_worker.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_WorkReportWorker _$WorkReportWorkerFromJson(Map<String, dynamic> json) =>
    _WorkReportWorker(
      tierId: json['tierId'] as String,
      fullName: json['fullName'] as String,
      taskCount: (json['taskCount'] as num).toInt(),
      zoneCount: (json['zoneCount'] as num).toInt(),
      lines: (json['lines'] as List<dynamic>)
          .map((e) => WorkReportLine.fromJson(e as Map<String, dynamic>))
          .toList(),
      totals: (json['totals'] as List<dynamic>)
          .map((e) => Quantity.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$WorkReportWorkerToJson(_WorkReportWorker instance) =>
    <String, dynamic>{
      'tierId': instance.tierId,
      'fullName': instance.fullName,
      'taskCount': instance.taskCount,
      'zoneCount': instance.zoneCount,
      'lines': instance.lines,
      'totals': instance.totals,
    };
