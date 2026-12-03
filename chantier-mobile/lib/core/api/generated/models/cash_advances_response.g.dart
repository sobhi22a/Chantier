// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cash_advances_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CashAdvancesResponse _$CashAdvancesResponseFromJson(
  Map<String, dynamic> json,
) => _CashAdvancesResponse(
  month: json['month'] as String,
  total: (json['total'] as num).toDouble(),
  rejectedTotal: (json['rejectedTotal'] as num).toDouble(),
  items: (json['items'] as List<dynamic>)
      .map((e) => CashAdvancePerson.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$CashAdvancesResponseToJson(
  _CashAdvancesResponse instance,
) => <String, dynamic>{
  'month': instance.month,
  'total': instance.total,
  'rejectedTotal': instance.rejectedTotal,
  'items': instance.items,
};
