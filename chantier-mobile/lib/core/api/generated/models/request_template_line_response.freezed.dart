// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'request_template_line_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$RequestTemplateLineResponse {

 ProductRefResponse get product; Quantity get quantity; bool get productActive;
/// Create a copy of RequestTemplateLineResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RequestTemplateLineResponseCopyWith<RequestTemplateLineResponse> get copyWith => _$RequestTemplateLineResponseCopyWithImpl<RequestTemplateLineResponse>(this as RequestTemplateLineResponse, _$identity);

  /// Serializes this RequestTemplateLineResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RequestTemplateLineResponse&&(identical(other.product, product) || other.product == product)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.productActive, productActive) || other.productActive == productActive));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,product,quantity,productActive);

@override
String toString() {
  return 'RequestTemplateLineResponse(product: $product, quantity: $quantity, productActive: $productActive)';
}


}

/// @nodoc
abstract mixin class $RequestTemplateLineResponseCopyWith<$Res>  {
  factory $RequestTemplateLineResponseCopyWith(RequestTemplateLineResponse value, $Res Function(RequestTemplateLineResponse) _then) = _$RequestTemplateLineResponseCopyWithImpl;
@useResult
$Res call({
 ProductRefResponse product, Quantity quantity, bool productActive
});



}
/// @nodoc
class _$RequestTemplateLineResponseCopyWithImpl<$Res>
    implements $RequestTemplateLineResponseCopyWith<$Res> {
  _$RequestTemplateLineResponseCopyWithImpl(this._self, this._then);

  final RequestTemplateLineResponse _self;
  final $Res Function(RequestTemplateLineResponse) _then;

/// Create a copy of RequestTemplateLineResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? product = null,Object? quantity = null,Object? productActive = null,}) {
  return _then(_self.copyWith(
product: null == product ? _self.product : product // ignore: cast_nullable_to_non_nullable
as ProductRefResponse,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as Quantity,productActive: null == productActive ? _self.productActive : productActive // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _RequestTemplateLineResponse implements RequestTemplateLineResponse {
  const _RequestTemplateLineResponse({required this.product, required this.quantity, required this.productActive});
  factory _RequestTemplateLineResponse.fromJson(Map<String, dynamic> json) => _$RequestTemplateLineResponseFromJson(json);

@override final  ProductRefResponse product;
@override final  Quantity quantity;
@override final  bool productActive;

/// Create a copy of RequestTemplateLineResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RequestTemplateLineResponseCopyWith<_RequestTemplateLineResponse> get copyWith => __$RequestTemplateLineResponseCopyWithImpl<_RequestTemplateLineResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RequestTemplateLineResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _RequestTemplateLineResponse&&(identical(other.product, product) || other.product == product)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.productActive, productActive) || other.productActive == productActive));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,product,quantity,productActive);

@override
String toString() {
  return 'RequestTemplateLineResponse(product: $product, quantity: $quantity, productActive: $productActive)';
}


}

/// @nodoc
abstract mixin class _$RequestTemplateLineResponseCopyWith<$Res> implements $RequestTemplateLineResponseCopyWith<$Res> {
  factory _$RequestTemplateLineResponseCopyWith(_RequestTemplateLineResponse value, $Res Function(_RequestTemplateLineResponse) _then) = __$RequestTemplateLineResponseCopyWithImpl;
@override @useResult
$Res call({
 ProductRefResponse product, Quantity quantity, bool productActive
});



}
/// @nodoc
class __$RequestTemplateLineResponseCopyWithImpl<$Res>
    implements _$RequestTemplateLineResponseCopyWith<$Res> {
  __$RequestTemplateLineResponseCopyWithImpl(this._self, this._then);

  final _RequestTemplateLineResponse _self;
  final $Res Function(_RequestTemplateLineResponse) _then;

/// Create a copy of RequestTemplateLineResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? product = null,Object? quantity = null,Object? productActive = null,}) {
  return _then(_RequestTemplateLineResponse(
product: null == product ? _self.product : product // ignore: cast_nullable_to_non_nullable
as ProductRefResponse,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as Quantity,productActive: null == productActive ? _self.productActive : productActive // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
