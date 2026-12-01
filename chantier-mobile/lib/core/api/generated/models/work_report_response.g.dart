// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'work_report_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_WorkReportResponse _$WorkReportResponseFromJson(Map<String, dynamic> json) =>
    _WorkReportResponse(
      siteId: json['siteId'] as String,
      month: json['month'] as String?,
      workers: (json['workers'] as List<dynamic>)
          .map((e) => WorkReportWorker.fromJson(e as Map<String, dynamic>))
          .toList(),
      totals: (json['totals'] as List<dynamic>)
          .map((e) => Quantity.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$WorkReportResponseToJson(_WorkReportResponse instance) =>
    <String, dynamic>{
      'siteId': instance.siteId,
      'month': instance.month,
      'workers': instance.workers,
      'totals': instance.totals,
    };
