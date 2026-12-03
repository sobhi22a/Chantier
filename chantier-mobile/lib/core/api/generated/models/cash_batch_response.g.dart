// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cash_batch_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CashBatchResponse _$CashBatchResponseFromJson(Map<String, dynamic> json) =>
    _CashBatchResponse(
      results: (json['results'] as List<dynamic>)
          .map((e) => CashBatchItemResult.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$CashBatchResponseToJson(_CashBatchResponse instance) =>
    <String, dynamic>{'results': instance.results};
