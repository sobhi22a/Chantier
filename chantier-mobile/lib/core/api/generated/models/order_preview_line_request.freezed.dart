// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'order_preview_line_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$OrderPreviewLineRequest {

 String get requestId;/// Prix saisi, s'il diffère de la fiche produit.
 double? get unitPrice;
/// Create a copy of OrderPreviewLineRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OrderPreviewLineRequestCopyWith<OrderPreviewLineRequest> get copyWith => _$OrderPreviewLineRequestCopyWithImpl<OrderPreviewLineRequest>(this as OrderPreviewLineRequest, _$identity);

  /// Serializes this OrderPreviewLineRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OrderPreviewLineRequest&&(identical(other.requestId, requestId) || other.requestId == requestId)&&(identical(other.unitPrice, unitPrice) || other.unitPrice == unitPrice));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,requestId,unitPrice);

@override
String toString() {
  return 'OrderPreviewLineRequest(requestId: $requestId, unitPrice: $unitPrice)';
}


}

/// @nodoc
abstract mixin class $OrderPreviewLineRequestCopyWith<$Res>  {
  factory $OrderPreviewLineRequestCopyWith(OrderPreviewLineRequest value, $Res Function(OrderPreviewLineRequest) _then) = _$OrderPreviewLineRequestCopyWithImpl;
@useResult
$Res call({
 String requestId, double? unitPrice
});



}
/// @nodoc
class _$OrderPreviewLineRequestCopyWithImpl<$Res>
    implements $OrderPreviewLineRequestCopyWith<$Res> {
  _$OrderPreviewLineRequestCopyWithImpl(this._self, this._then);

  final OrderPreviewLineRequest _self;
  final $Res Function(OrderPreviewLineRequest) _then;

/// Create a copy of OrderPreviewLineRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? requestId = null,Object? unitPrice = freezed,}) {
  return _then(_self.copyWith(
requestId: null == requestId ? _self.requestId : requestId // ignore: cast_nullable_to_non_nullable
as String,unitPrice: freezed == unitPrice ? _self.unitPrice : unitPrice // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _OrderPreviewLineRequest implements OrderPreviewLineRequest {
  const _OrderPreviewLineRequest({required this.requestId, this.unitPrice});
  factory _OrderPreviewLineRequest.fromJson(Map<String, dynamic> json) => _$OrderPreviewLineRequestFromJson(json);

@override final  String requestId;
/// Prix saisi, s'il diffère de la fiche produit.
@override final  double? unitPrice;

/// Create a copy of OrderPreviewLineRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OrderPreviewLineRequestCopyWith<_OrderPreviewLineRequest> get copyWith => __$OrderPreviewLineRequestCopyWithImpl<_OrderPreviewLineRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$OrderPreviewLineRequestToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _OrderPreviewLineRequest&&(identical(other.requestId, requestId) || other.requestId == requestId)&&(identical(other.unitPrice, unitPrice) || other.unitPrice == unitPrice));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,requestId,unitPrice);

@override
String toString() {
  return 'OrderPreviewLineRequest(requestId: $requestId, unitPrice: $unitPrice)';
}


}

/// @nodoc
abstract mixin class _$OrderPreviewLineRequestCopyWith<$Res> implements $OrderPreviewLineRequestCopyWith<$Res> {
  factory _$OrderPreviewLineRequestCopyWith(_OrderPreviewLineRequest value, $Res Function(_OrderPreviewLineRequest) _then) = __$OrderPreviewLineRequestCopyWithImpl;
@override @useResult
$Res call({
 String requestId, double? unitPrice
});



}
/// @nodoc
class __$OrderPreviewLineRequestCopyWithImpl<$Res>
    implements _$OrderPreviewLineRequestCopyWith<$Res> {
  __$OrderPreviewLineRequestCopyWithImpl(this._self, this._then);

  final _OrderPreviewLineRequest _self;
  final $Res Function(_OrderPreviewLineRequest) _then;

/// Create a copy of OrderPreviewLineRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? requestId = null,Object? unitPrice = freezed,}) {
  return _then(_OrderPreviewLineRequest(
requestId: null == requestId ? _self.requestId : requestId // ignore: cast_nullable_to_non_nullable
as String,unitPrice: freezed == unitPrice ? _self.unitPrice : unitPrice // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}


}

// dart format on
