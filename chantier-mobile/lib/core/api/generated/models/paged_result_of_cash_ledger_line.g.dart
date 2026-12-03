// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'paged_result_of_cash_ledger_line.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PagedResultOfCashLedgerLine _$PagedResultOfCashLedgerLineFromJson(
  Map<String, dynamic> json,
) => _PagedResultOfCashLedgerLine(
  items: (json['items'] as List<dynamic>)
      .map((e) => CashLedgerLine.fromJson(e as Map<String, dynamic>))
      .toList(),
  page: (json['page'] as num).toInt(),
  pageSize: (json['pageSize'] as num).toInt(),
  totalCount: (json['totalCount'] as num).toInt(),
);

Map<String, dynamic> _$PagedResultOfCashLedgerLineToJson(
  _PagedResultOfCashLedgerLine instance,
) => <String, dynamic>{
  'items': instance.items,
  'page': instance.page,
  'pageSize': instance.pageSize,
  'totalCount': instance.totalCount,
};
