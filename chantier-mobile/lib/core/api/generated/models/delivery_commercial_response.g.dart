// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'delivery_commercial_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_DeliveryCommercialResponse _$DeliveryCommercialResponseFromJson(
  Map<String, dynamic> json,
) => _DeliveryCommercialResponse(
  amount: (json['amount'] as num).toDouble(),
  unitPrice: (json['unitPrice'] as num?)?.toDouble(),
);

Map<String, dynamic> _$DeliveryCommercialResponseToJson(
  _DeliveryCommercialResponse instance,
) => <String, dynamic>{
  'amount': instance.amount,
  'unitPrice': instance.unitPrice,
};
