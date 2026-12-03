// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order_preview_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_OrderPreviewRequest _$OrderPreviewRequestFromJson(Map<String, dynamic> json) =>
    _OrderPreviewRequest(
      lines: (json['lines'] as List<dynamic>)
          .map(
            (e) => OrderPreviewLineRequest.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
    );

Map<String, dynamic> _$OrderPreviewRequestToJson(
  _OrderPreviewRequest instance,
) => <String, dynamic>{'lines': instance.lines};
