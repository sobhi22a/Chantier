// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order_preview_line_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_OrderPreviewLineRequest _$OrderPreviewLineRequestFromJson(
  Map<String, dynamic> json,
) => _OrderPreviewLineRequest(
  requestId: json['requestId'] as String,
  unitPrice: (json['unitPrice'] as num?)?.toDouble(),
);

Map<String, dynamic> _$OrderPreviewLineRequestToJson(
  _OrderPreviewLineRequest instance,
) => <String, dynamic>{
  'requestId': instance.requestId,
  'unitPrice': instance.unitPrice,
};
