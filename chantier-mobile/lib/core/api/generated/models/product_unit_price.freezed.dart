// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'product_unit_price.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ProductUnitPrice {

 MeasureUnit get unit; double get price;
/// Create a copy of ProductUnitPrice
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProductUnitPriceCopyWith<ProductUnitPrice> get copyWith => _$ProductUnitPriceCopyWithImpl<ProductUnitPrice>(this as ProductUnitPrice, _$identity);

  /// Serializes this ProductUnitPrice to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProductUnitPrice&&(identical(other.unit, unit) || other.unit == unit)&&(identical(other.price, price) || other.price == price));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,unit,price);

@override
String toString() {
  return 'ProductUnitPrice(unit: $unit, price: $price)';
}


}

/// @nodoc
abstract mixin class $ProductUnitPriceCopyWith<$Res>  {
  factory $ProductUnitPriceCopyWith(ProductUnitPrice value, $Res Function(ProductUnitPrice) _then) = _$ProductUnitPriceCopyWithImpl;
@useResult
$Res call({
 MeasureUnit unit, double price
});



}
/// @nodoc
class _$ProductUnitPriceCopyWithImpl<$Res>
    implements $ProductUnitPriceCopyWith<$Res> {
  _$ProductUnitPriceCopyWithImpl(this._self, this._then);

  final ProductUnitPrice _self;
  final $Res Function(ProductUnitPrice) _then;

/// Create a copy of ProductUnitPrice
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? unit = null,Object? price = null,}) {
  return _then(_self.copyWith(
unit: null == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as MeasureUnit,price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _ProductUnitPrice implements ProductUnitPrice {
  const _ProductUnitPrice({required this.unit, required this.price});
  factory _ProductUnitPrice.fromJson(Map<String, dynamic> json) => _$ProductUnitPriceFromJson(json);

@override final  MeasureUnit unit;
@override final  double price;

/// Create a copy of ProductUnitPrice
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProductUnitPriceCopyWith<_ProductUnitPrice> get copyWith => __$ProductUnitPriceCopyWithImpl<_ProductUnitPrice>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ProductUnitPriceToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProductUnitPrice&&(identical(other.unit, unit) || other.unit == unit)&&(identical(other.price, price) || other.price == price));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,unit,price);

@override
String toString() {
  return 'ProductUnitPrice(unit: $unit, price: $price)';
}


}

/// @nodoc
abstract mixin class _$ProductUnitPriceCopyWith<$Res> implements $ProductUnitPriceCopyWith<$Res> {
  factory _$ProductUnitPriceCopyWith(_ProductUnitPrice value, $Res Function(_ProductUnitPrice) _then) = __$ProductUnitPriceCopyWithImpl;
@override @useResult
$Res call({
 MeasureUnit unit, double price
});



}
/// @nodoc
class __$ProductUnitPriceCopyWithImpl<$Res>
    implements _$ProductUnitPriceCopyWith<$Res> {
  __$ProductUnitPriceCopyWithImpl(this._self, this._then);

  final _ProductUnitPrice _self;
  final $Res Function(_ProductUnitPrice) _then;

/// Create a copy of ProductUnitPrice
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? unit = null,Object? price = null,}) {
  return _then(_ProductUnitPrice(
unit: null == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as MeasureUnit,price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

// dart format on
