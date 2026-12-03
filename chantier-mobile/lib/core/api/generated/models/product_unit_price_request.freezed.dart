// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'product_unit_price_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ProductUnitPriceRequest {

 MeasureUnit? get unit;/// Supérieur à 0, 2 décimales au plus.
 double get price;
/// Create a copy of ProductUnitPriceRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProductUnitPriceRequestCopyWith<ProductUnitPriceRequest> get copyWith => _$ProductUnitPriceRequestCopyWithImpl<ProductUnitPriceRequest>(this as ProductUnitPriceRequest, _$identity);

  /// Serializes this ProductUnitPriceRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProductUnitPriceRequest&&(identical(other.unit, unit) || other.unit == unit)&&(identical(other.price, price) || other.price == price));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,unit,price);

@override
String toString() {
  return 'ProductUnitPriceRequest(unit: $unit, price: $price)';
}


}

/// @nodoc
abstract mixin class $ProductUnitPriceRequestCopyWith<$Res>  {
  factory $ProductUnitPriceRequestCopyWith(ProductUnitPriceRequest value, $Res Function(ProductUnitPriceRequest) _then) = _$ProductUnitPriceRequestCopyWithImpl;
@useResult
$Res call({
 MeasureUnit? unit, double price
});



}
/// @nodoc
class _$ProductUnitPriceRequestCopyWithImpl<$Res>
    implements $ProductUnitPriceRequestCopyWith<$Res> {
  _$ProductUnitPriceRequestCopyWithImpl(this._self, this._then);

  final ProductUnitPriceRequest _self;
  final $Res Function(ProductUnitPriceRequest) _then;

/// Create a copy of ProductUnitPriceRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? unit = freezed,Object? price = null,}) {
  return _then(_self.copyWith(
unit: freezed == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as MeasureUnit?,price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _ProductUnitPriceRequest implements ProductUnitPriceRequest {
  const _ProductUnitPriceRequest({required this.unit, required this.price});
  factory _ProductUnitPriceRequest.fromJson(Map<String, dynamic> json) => _$ProductUnitPriceRequestFromJson(json);

@override final  MeasureUnit? unit;
/// Supérieur à 0, 2 décimales au plus.
@override final  double price;

/// Create a copy of ProductUnitPriceRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProductUnitPriceRequestCopyWith<_ProductUnitPriceRequest> get copyWith => __$ProductUnitPriceRequestCopyWithImpl<_ProductUnitPriceRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ProductUnitPriceRequestToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProductUnitPriceRequest&&(identical(other.unit, unit) || other.unit == unit)&&(identical(other.price, price) || other.price == price));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,unit,price);

@override
String toString() {
  return 'ProductUnitPriceRequest(unit: $unit, price: $price)';
}


}

/// @nodoc
abstract mixin class _$ProductUnitPriceRequestCopyWith<$Res> implements $ProductUnitPriceRequestCopyWith<$Res> {
  factory _$ProductUnitPriceRequestCopyWith(_ProductUnitPriceRequest value, $Res Function(_ProductUnitPriceRequest) _then) = __$ProductUnitPriceRequestCopyWithImpl;
@override @useResult
$Res call({
 MeasureUnit? unit, double price
});



}
/// @nodoc
class __$ProductUnitPriceRequestCopyWithImpl<$Res>
    implements _$ProductUnitPriceRequestCopyWith<$Res> {
  __$ProductUnitPriceRequestCopyWithImpl(this._self, this._then);

  final _ProductUnitPriceRequest _self;
  final $Res Function(_ProductUnitPriceRequest) _then;

/// Create a copy of ProductUnitPriceRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? unit = freezed,Object? price = null,}) {
  return _then(_ProductUnitPriceRequest(
unit: freezed == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as MeasureUnit?,price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

// dart format on
