// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'purchase_order_line_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PurchaseOrderLineRequest _$PurchaseOrderLineRequestFromJson(
  Map<String, dynamic> json,
) => _PurchaseOrderLineRequest(
  requestId: json['requestId'] as String,
  expectedAmount: (json['expectedAmount'] as num?)?.toDouble(),
  unitPrice: (json['unitPrice'] as num?)?.toDouble(),
);

Map<String, dynamic> _$PurchaseOrderLineRequestToJson(
  _PurchaseOrderLineRequest instance,
) => <String, dynamic>{
  'requestId': instance.requestId,
  'expectedAmount': instance.expectedAmount,
  'unitPrice': instance.unitPrice,
};
