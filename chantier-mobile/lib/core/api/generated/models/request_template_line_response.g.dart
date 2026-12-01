// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'request_template_line_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_RequestTemplateLineResponse _$RequestTemplateLineResponseFromJson(
  Map<String, dynamic> json,
) => _RequestTemplateLineResponse(
  product: ProductRefResponse.fromJson(json['product'] as Map<String, dynamic>),
  quantity: Quantity.fromJson(json['quantity'] as Map<String, dynamic>),
  productActive: json['productActive'] as bool,
);

Map<String, dynamic> _$RequestTemplateLineResponseToJson(
  _RequestTemplateLineResponse instance,
) => <String, dynamic>{
  'product': instance.product,
  'quantity': instance.quantity,
  'productActive': instance.productActive,
};
