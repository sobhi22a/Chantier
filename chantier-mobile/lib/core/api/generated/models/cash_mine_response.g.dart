// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cash_mine_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CashMineResponse _$CashMineResponseFromJson(Map<String, dynamic> json) =>
    _CashMineResponse(
      items: (json['items'] as List<dynamic>)
          .map((e) => CashBoxResponse.fromJson(e as Map<String, dynamic>))
          .toList(),
      totalBalance: (json['totalBalance'] as num).toDouble(),
    );

Map<String, dynamic> _$CashMineResponseToJson(_CashMineResponse instance) =>
    <String, dynamic>{
      'items': instance.items,
      'totalBalance': instance.totalBalance,
    };
