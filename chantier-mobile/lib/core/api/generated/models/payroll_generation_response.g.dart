// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'payroll_generation_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PayrollGenerationResponse _$PayrollGenerationResponseFromJson(
  Map<String, dynamic> json,
) => _PayrollGenerationResponse(
  createdCount: (json['createdCount'] as num).toInt(),
  skipped: (json['skipped'] as List<dynamic>)
      .map((e) => PayrollSkipped.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$PayrollGenerationResponseToJson(
  _PayrollGenerationResponse instance,
) => <String, dynamic>{
  'createdCount': instance.createdCount,
  'skipped': instance.skipped,
};
