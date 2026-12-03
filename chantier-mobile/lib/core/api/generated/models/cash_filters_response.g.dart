// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cash_filters_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CashFiltersResponse _$CashFiltersResponseFromJson(Map<String, dynamic> json) =>
    _CashFiltersResponse(
      holders: (json['holders'] as List<dynamic>)
          .map((e) => CashPersonRef.fromJson(e as Map<String, dynamic>))
          .toList(),
      sites: (json['sites'] as List<dynamic>)
          .map((e) => CashSiteRef.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$CashFiltersResponseToJson(
  _CashFiltersResponse instance,
) => <String, dynamic>{'holders': instance.holders, 'sites': instance.sites};
