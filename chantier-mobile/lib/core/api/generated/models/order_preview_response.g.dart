// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order_preview_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_OrderPreviewResponse _$OrderPreviewResponseFromJson(
  Map<String, dynamic> json,
) => _OrderPreviewResponse(
  lines: (json['lines'] as List<dynamic>)
      .map((e) => OrderPreviewLineResponse.fromJson(e as Map<String, dynamic>))
      .toList(),
  commercial: json['commercial'] == null
      ? null
      : PurchaseOrderCommercialResponse.fromJson(
          json['commercial'] as Map<String, dynamic>,
        ),
);

Map<String, dynamic> _$OrderPreviewResponseToJson(
  _OrderPreviewResponse instance,
) => <String, dynamic>{
  'lines': instance.lines,
  'commercial': instance.commercial,
};
