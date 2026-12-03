// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'paged_result_of_cash_expense_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PagedResultOfCashExpenseResponse _$PagedResultOfCashExpenseResponseFromJson(
  Map<String, dynamic> json,
) => _PagedResultOfCashExpenseResponse(
  items: (json['items'] as List<dynamic>)
      .map((e) => CashExpenseResponse.fromJson(e as Map<String, dynamic>))
      .toList(),
  page: (json['page'] as num).toInt(),
  pageSize: (json['pageSize'] as num).toInt(),
  totalCount: (json['totalCount'] as num).toInt(),
);

Map<String, dynamic> _$PagedResultOfCashExpenseResponseToJson(
  _PagedResultOfCashExpenseResponse instance,
) => <String, dynamic>{
  'items': instance.items,
  'page': instance.page,
  'pageSize': instance.pageSize,
  'totalCount': instance.totalCount,
};
