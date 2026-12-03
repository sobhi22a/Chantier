// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order_preview_line_commercial_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_OrderPreviewLineCommercialResponse
_$OrderPreviewLineCommercialResponseFromJson(Map<String, dynamic> json) =>
    _OrderPreviewLineCommercialResponse(
      unitPrice: (json['unitPrice'] as num).toDouble(),
      priceUnit: MeasureUnit.fromJson(json['priceUnit'] as String),
      amount: (json['amount'] as num).toDouble(),
      productUnitPrice: (json['productUnitPrice'] as num).toDouble(),
    );

Map<String, dynamic> _$OrderPreviewLineCommercialResponseToJson(
  _OrderPreviewLineCommercialResponse instance,
) => <String, dynamic>{
  'unitPrice': instance.unitPrice,
  'priceUnit': instance.priceUnit,
  'amount': instance.amount,
  'productUnitPrice': instance.productUnitPrice,
};
