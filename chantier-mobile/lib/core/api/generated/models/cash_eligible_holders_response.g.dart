// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cash_eligible_holders_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CashEligibleHoldersResponse _$CashEligibleHoldersResponseFromJson(
  Map<String, dynamic> json,
) => _CashEligibleHoldersResponse(
  items: (json['items'] as List<dynamic>)
      .map((e) => CashEligibleHolder.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$CashEligibleHoldersResponseToJson(
  _CashEligibleHoldersResponse instance,
) => <String, dynamic>{'items': instance.items};
