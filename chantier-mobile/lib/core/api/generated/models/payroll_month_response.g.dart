// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'payroll_month_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PayrollMonthResponse _$PayrollMonthResponseFromJson(
  Map<String, dynamic> json,
) => _PayrollMonthResponse(
  month: json['month'] as String,
  total: (json['total'] as num).toDouble(),
  paid: (json['paid'] as num).toDouble(),
  remaining: (json['remaining'] as num).toDouble(),
  unpaidCount: (json['unpaidCount'] as num).toInt(),
  rows: (json['rows'] as List<dynamic>)
      .map((e) => PayrollRow.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$PayrollMonthResponseToJson(
  _PayrollMonthResponse instance,
) => <String, dynamic>{
  'month': instance.month,
  'total': instance.total,
  'paid': instance.paid,
  'remaining': instance.remaining,
  'unpaidCount': instance.unpaidCount,
  'rows': instance.rows,
};
