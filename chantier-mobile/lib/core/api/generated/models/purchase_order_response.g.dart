// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'purchase_order_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PurchaseOrderResponse _$PurchaseOrderResponseFromJson(
  Map<String, dynamic> json,
) => _PurchaseOrderResponse(
  id: json['id'] as String,
  number: json['number'] as String,
  supplierId: json['supplierId'] as String,
  supplierName: json['supplierName'] as String?,
  orderDate: DateTime.parse(json['orderDate'] as String),
  lines: (json['lines'] as List<dynamic>)
      .map((e) => PurchaseOrderLineResponse.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$PurchaseOrderResponseToJson(
  _PurchaseOrderResponse instance,
) => <String, dynamic>{
  'id': instance.id,
  'number': instance.number,
  'supplierId': instance.supplierId,
  'supplierName': instance.supplierName,
  'orderDate': instance.orderDate.toIso8601String(),
  'lines': instance.lines,
};
