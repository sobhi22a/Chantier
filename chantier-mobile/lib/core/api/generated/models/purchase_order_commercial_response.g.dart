// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'purchase_order_commercial_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PurchaseOrderCommercialResponse _$PurchaseOrderCommercialResponseFromJson(
  Map<String, dynamic> json,
) => _PurchaseOrderCommercialResponse(
  total: (json['total'] as num).toDouble(),
  unpricedLineCount: (json['unpricedLineCount'] as num).toInt(),
);

Map<String, dynamic> _$PurchaseOrderCommercialResponseToJson(
  _PurchaseOrderCommercialResponse instance,
) => <String, dynamic>{
  'total': instance.total,
  'unpricedLineCount': instance.unpricedLineCount,
};
