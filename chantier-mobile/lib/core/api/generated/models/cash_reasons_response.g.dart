// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cash_reasons_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CashReasonsResponse _$CashReasonsResponseFromJson(Map<String, dynamic> json) =>
    _CashReasonsResponse(
      noProof: (json['noProof'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      expenseCancellation: (json['expenseCancellation'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      expenseRejection: (json['expenseRejection'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      fundingDispute: (json['fundingDispute'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
    );

Map<String, dynamic> _$CashReasonsResponseToJson(
  _CashReasonsResponse instance,
) => <String, dynamic>{
  'noProof': instance.noProof,
  'expenseCancellation': instance.expenseCancellation,
  'expenseRejection': instance.expenseRejection,
  'fundingDispute': instance.fundingDispute,
};
