// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cash_holders_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CashHoldersResponse _$CashHoldersResponseFromJson(Map<String, dynamic> json) =>
    _CashHoldersResponse(
      items: (json['items'] as List<dynamic>)
          .map((e) => CashHolderResponse.fromJson(e as Map<String, dynamic>))
          .toList(),
      page: (json['page'] as num).toInt(),
      pageSize: (json['pageSize'] as num).toInt(),
      totalCount: (json['totalCount'] as num).toInt(),
      totals: CashHolderTotals.fromJson(json['totals'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$CashHoldersResponseToJson(
  _CashHoldersResponse instance,
) => <String, dynamic>{
  'items': instance.items,
  'page': instance.page,
  'pageSize': instance.pageSize,
  'totalCount': instance.totalCount,
  'totals': instance.totals,
};
