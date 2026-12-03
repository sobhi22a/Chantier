// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'order_preview_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$OrderPreviewResponse {

 List<OrderPreviewLineResponse> get lines;/// Total des lignes chiffrées ; absent sans `Prices.View`.
 PurchaseOrderCommercialResponse? get commercial;
/// Create a copy of OrderPreviewResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OrderPreviewResponseCopyWith<OrderPreviewResponse> get copyWith => _$OrderPreviewResponseCopyWithImpl<OrderPreviewResponse>(this as OrderPreviewResponse, _$identity);

  /// Serializes this OrderPreviewResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OrderPreviewResponse&&const DeepCollectionEquality().equals(other.lines, lines)&&(identical(other.commercial, commercial) || other.commercial == commercial));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(lines),commercial);

@override
String toString() {
  return 'OrderPreviewResponse(lines: $lines, commercial: $commercial)';
}


}

/// @nodoc
abstract mixin class $OrderPreviewResponseCopyWith<$Res>  {
  factory $OrderPreviewResponseCopyWith(OrderPreviewResponse value, $Res Function(OrderPreviewResponse) _then) = _$OrderPreviewResponseCopyWithImpl;
@useResult
$Res call({
 List<OrderPreviewLineResponse> lines, PurchaseOrderCommercialResponse? commercial
});



}
/// @nodoc
class _$OrderPreviewResponseCopyWithImpl<$Res>
    implements $OrderPreviewResponseCopyWith<$Res> {
  _$OrderPreviewResponseCopyWithImpl(this._self, this._then);

  final OrderPreviewResponse _self;
  final $Res Function(OrderPreviewResponse) _then;

/// Create a copy of OrderPreviewResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? lines = null,Object? commercial = freezed,}) {
  return _then(_self.copyWith(
lines: null == lines ? _self.lines : lines // ignore: cast_nullable_to_non_nullable
as List<OrderPreviewLineResponse>,commercial: freezed == commercial ? _self.commercial : commercial // ignore: cast_nullable_to_non_nullable
as PurchaseOrderCommercialResponse?,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _OrderPreviewResponse implements OrderPreviewResponse {
  const _OrderPreviewResponse({required final  List<OrderPreviewLineResponse> lines, this.commercial}): _lines = lines;
  factory _OrderPreviewResponse.fromJson(Map<String, dynamic> json) => _$OrderPreviewResponseFromJson(json);

 final  List<OrderPreviewLineResponse> _lines;
@override List<OrderPreviewLineResponse> get lines {
  if (_lines is EqualUnmodifiableListView) return _lines;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_lines);
}

/// Total des lignes chiffrées ; absent sans `Prices.View`.
@override final  PurchaseOrderCommercialResponse? commercial;

/// Create a copy of OrderPreviewResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OrderPreviewResponseCopyWith<_OrderPreviewResponse> get copyWith => __$OrderPreviewResponseCopyWithImpl<_OrderPreviewResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$OrderPreviewResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _OrderPreviewResponse&&const DeepCollectionEquality().equals(other._lines, _lines)&&(identical(other.commercial, commercial) || other.commercial == commercial));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_lines),commercial);

@override
String toString() {
  return 'OrderPreviewResponse(lines: $lines, commercial: $commercial)';
}


}

/// @nodoc
abstract mixin class _$OrderPreviewResponseCopyWith<$Res> implements $OrderPreviewResponseCopyWith<$Res> {
  factory _$OrderPreviewResponseCopyWith(_OrderPreviewResponse value, $Res Function(_OrderPreviewResponse) _then) = __$OrderPreviewResponseCopyWithImpl;
@override @useResult
$Res call({
 List<OrderPreviewLineResponse> lines, PurchaseOrderCommercialResponse? commercial
});



}
/// @nodoc
class __$OrderPreviewResponseCopyWithImpl<$Res>
    implements _$OrderPreviewResponseCopyWith<$Res> {
  __$OrderPreviewResponseCopyWithImpl(this._self, this._then);

  final _OrderPreviewResponse _self;
  final $Res Function(_OrderPreviewResponse) _then;

/// Create a copy of OrderPreviewResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? lines = null,Object? commercial = freezed,}) {
  return _then(_OrderPreviewResponse(
lines: null == lines ? _self._lines : lines // ignore: cast_nullable_to_non_nullable
as List<OrderPreviewLineResponse>,commercial: freezed == commercial ? _self.commercial : commercial // ignore: cast_nullable_to_non_nullable
as PurchaseOrderCommercialResponse?,
  ));
}


}

// dart format on
