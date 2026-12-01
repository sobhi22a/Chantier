// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'purchase_order_detail_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PurchaseOrderDetailResponse _$PurchaseOrderDetailResponseFromJson(
  Map<String, dynamic> json,
) => _PurchaseOrderDetailResponse(
  id: json['id'] as String,
  number: json['number'] as String,
  orderDate: DateTime.parse(json['orderDate'] as String),
  supplierId: json['supplierId'] as String,
  supplierName: json['supplierName'] as String?,
  siteId: json['siteId'] as String,
  siteCode: json['siteCode'] as String,
  siteName: json['siteName'] as String,
  lines: (json['lines'] as List<dynamic>)
      .map((e) => MaterialRequestResponse.fromJson(e as Map<String, dynamic>))
      .toList(),
  supplierPhone: json['supplierPhone'] as String?,
  siteNameAr: json['siteNameAr'] as String?,
  commercial: json['commercial'] == null
      ? null
      : PurchaseOrderCommercialResponse.fromJson(
          json['commercial'] as Map<String, dynamic>,
        ),
);

Map<String, dynamic> _$PurchaseOrderDetailResponseToJson(
  _PurchaseOrderDetailResponse instance,
) => <String, dynamic>{
  'id': instance.id,
  'number': instance.number,
  'orderDate': instance.orderDate.toIso8601String(),
  'supplierId': instance.supplierId,
  'supplierName': instance.supplierName,
  'siteId': instance.siteId,
  'siteCode': instance.siteCode,
  'siteName': instance.siteName,
  'lines': instance.lines,
  'supplierPhone': instance.supplierPhone,
  'siteNameAr': instance.siteNameAr,
  'commercial': instance.commercial,
};
