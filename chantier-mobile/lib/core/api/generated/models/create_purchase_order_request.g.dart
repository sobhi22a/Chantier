// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_purchase_order_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CreatePurchaseOrderRequest _$CreatePurchaseOrderRequestFromJson(
  Map<String, dynamic> json,
) => _CreatePurchaseOrderRequest(
  clientId: json['clientId'] as String,
  supplierId: json['supplierId'] as String,
  lines: (json['lines'] as List<dynamic>)
      .map((e) => PurchaseOrderLineRequest.fromJson(e as Map<String, dynamic>))
      .toList(),
  orderDate: json['orderDate'] == null
      ? null
      : DateTime.parse(json['orderDate'] as String),
  expectedDeliveryDate: json['expectedDeliveryDate'] == null
      ? null
      : DateTime.parse(json['expectedDeliveryDate'] as String),
  purchaseOrderNumber: json['purchaseOrderNumber'] as String?,
  note: json['note'] as String?,
);

Map<String, dynamic> _$CreatePurchaseOrderRequestToJson(
  _CreatePurchaseOrderRequest instance,
) => <String, dynamic>{
  'clientId': instance.clientId,
  'supplierId': instance.supplierId,
  'lines': instance.lines,
  'orderDate': instance.orderDate?.toIso8601String(),
  'expectedDeliveryDate': instance.expectedDeliveryDate?.toIso8601String(),
  'purchaseOrderNumber': instance.purchaseOrderNumber,
  'note': instance.note,
};
