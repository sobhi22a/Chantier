// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cash_batch_item_result.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CashBatchItemResult _$CashBatchItemResultFromJson(Map<String, dynamic> json) =>
    _CashBatchItemResult(
      expenseId: json['expenseId'] as String,
      status: json['status'] as String,
      code: json['code'] as String?,
    );

Map<String, dynamic> _$CashBatchItemResultToJson(
  _CashBatchItemResult instance,
) => <String, dynamic>{
  'expenseId': instance.expenseId,
  'status': instance.status,
  'code': instance.code,
};
