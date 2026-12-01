// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'request_line_summary.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_RequestLineSummary _$RequestLineSummaryFromJson(Map<String, dynamic> json) =>
    _RequestLineSummary(
      id: json['id'] as String,
      lineNumber: (json['lineNumber'] as num).toInt(),
      number: json['number'] as String,
      product: ProductRefResponse.fromJson(
        json['product'] as Map<String, dynamic>,
      ),
      quantity: Quantity.fromJson(json['quantity'] as Map<String, dynamic>),
      status: RequestStatus.fromJson(json['status'] as String),
    );

Map<String, dynamic> _$RequestLineSummaryToJson(_RequestLineSummary instance) =>
    <String, dynamic>{
      'id': instance.id,
      'lineNumber': instance.lineNumber,
      'number': instance.number,
      'product': instance.product,
      'quantity': instance.quantity,
      'status': instance.status,
    };
