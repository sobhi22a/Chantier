// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'commercial.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Commercial _$CommercialFromJson(Map<String, dynamic> json) => _Commercial(
  amount: (json['amount'] as num).toDouble(),
  unitPrice: (json['unitPrice'] as num?)?.toDouble(),
);

Map<String, dynamic> _$CommercialToJson(_Commercial instance) =>
    <String, dynamic>{
      'amount': instance.amount,
      'unitPrice': instance.unitPrice,
    };
