// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order_preview_line_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_OrderPreviewLineResponse _$OrderPreviewLineResponseFromJson(
  Map<String, dynamic> json,
) => _OrderPreviewLineResponse(
  requestId: json['requestId'] as String,
  productId: json['productId'] as String?,
  blocker: json['blocker'] as String?,
  commercial: json['commercial'] == null
      ? null
      : OrderPreviewLineCommercialResponse.fromJson(
          json['commercial'] as Map<String, dynamic>,
        ),
);

Map<String, dynamic> _$OrderPreviewLineResponseToJson(
  _OrderPreviewLineResponse instance,
) => <String, dynamic>{
  'requestId': instance.requestId,
  'productId': instance.productId,
  'blocker': instance.blocker,
  'commercial': instance.commercial,
};
