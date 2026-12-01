// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'lines.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Lines _$LinesFromJson(Map<String, dynamic> json) => _Lines(
  id: json['id'] as String,
  lineNumber: (json['lineNumber'] as num).toInt(),
  number: json['number'] as String,
  product: Product2.fromJson(json['product'] as Map<String, dynamic>),
  quantity: Quantity.fromJson(json['quantity'] as Map<String, dynamic>),
  status: Status2.fromJson(json['status'] as String),
);

Map<String, dynamic> _$LinesToJson(_Lines instance) => <String, dynamic>{
  'id': instance.id,
  'lineNumber': instance.lineNumber,
  'number': instance.number,
  'product': instance.product,
  'quantity': instance.quantity,
  'status': instance.status,
};
