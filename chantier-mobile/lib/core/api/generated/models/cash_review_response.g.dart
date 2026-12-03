// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cash_review_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CashReviewResponse _$CashReviewResponseFromJson(Map<String, dynamic> json) =>
    _CashReviewResponse(
      reasonCode: json['reasonCode'] as String?,
      note: json['note'] as String?,
      byName: json['byName'] as String?,
      at: DateTime.parse(json['at'] as String),
    );

Map<String, dynamic> _$CashReviewResponseToJson(_CashReviewResponse instance) =>
    <String, dynamic>{
      'reasonCode': instance.reasonCode,
      'note': instance.note,
      'byName': instance.byName,
      'at': instance.at.toIso8601String(),
    };
