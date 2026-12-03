// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cash_advance_person.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CashAdvancePerson _$CashAdvancePersonFromJson(Map<String, dynamic> json) =>
    _CashAdvancePerson(
      tierId: json['tierId'] as String,
      fullName: json['fullName'] as String,
      total: (json['total'] as num).toDouble(),
      rejectedTotal: (json['rejectedTotal'] as num).toDouble(),
      sites: (json['sites'] as List<dynamic>)
          .map((e) => CashAdvanceSite.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$CashAdvancePersonToJson(_CashAdvancePerson instance) =>
    <String, dynamic>{
      'tierId': instance.tierId,
      'fullName': instance.fullName,
      'total': instance.total,
      'rejectedTotal': instance.rejectedTotal,
      'sites': instance.sites,
    };
