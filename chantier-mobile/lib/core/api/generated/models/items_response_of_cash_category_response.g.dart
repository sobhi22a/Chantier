// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'items_response_of_cash_category_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ItemsResponseOfCashCategoryResponse
_$ItemsResponseOfCashCategoryResponseFromJson(Map<String, dynamic> json) =>
    _ItemsResponseOfCashCategoryResponse(
      items: (json['items'] as List<dynamic>)
          .map((e) => CashCategoryResponse.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$ItemsResponseOfCashCategoryResponseToJson(
  _ItemsResponseOfCashCategoryResponse instance,
) => <String, dynamic>{'items': instance.items};
