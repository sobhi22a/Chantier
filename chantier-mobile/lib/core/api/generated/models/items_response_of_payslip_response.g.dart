// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'items_response_of_payslip_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ItemsResponseOfPayslipResponse _$ItemsResponseOfPayslipResponseFromJson(
  Map<String, dynamic> json,
) => _ItemsResponseOfPayslipResponse(
  items: (json['items'] as List<dynamic>)
      .map((e) => PayslipResponse.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$ItemsResponseOfPayslipResponseToJson(
  _ItemsResponseOfPayslipResponse instance,
) => <String, dynamic>{'items': instance.items};
