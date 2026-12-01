// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'request_template_line_body.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_RequestTemplateLineBody _$RequestTemplateLineBodyFromJson(
  Map<String, dynamic> json,
) => _RequestTemplateLineBody(
  quantity: json['quantity'] == null
      ? null
      : QuantityBody.fromJson(json['quantity'] as Map<String, dynamic>),
  productId: json['productId'] as String?,
  freeProductName: json['freeProductName'] as String?,
);

Map<String, dynamic> _$RequestTemplateLineBodyToJson(
  _RequestTemplateLineBody instance,
) => <String, dynamic>{
  'quantity': instance.quantity,
  'productId': instance.productId,
  'freeProductName': instance.freeProductName,
};
