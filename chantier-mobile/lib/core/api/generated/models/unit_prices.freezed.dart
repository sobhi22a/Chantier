// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'unit_prices.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$UnitPrices {

/// Unites du referentiel (skill `metier-chantier`), identifiees par leur <b>code stable</b> dans le JSON, la base et les vecteurs de calcul :.
/// `u ml m2 m3 kg t sac l h j pj ft`. Une quantite n'existe jamais sans unite (regle 1).
 Unit get unit; double get price;
/// Create a copy of UnitPrices
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UnitPricesCopyWith<UnitPrices> get copyWith => _$UnitPricesCopyWithImpl<UnitPrices>(this as UnitPrices, _$identity);

  /// Serializes this UnitPrices to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UnitPrices&&(identical(other.unit, unit) || other.unit == unit)&&(identical(other.price, price) || other.price == price));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,unit,price);

@override
String toString() {
  return 'UnitPrices(unit: $unit, price: $price)';
}


}

/// @nodoc
abstract mixin class $UnitPricesCopyWith<$Res>  {
  factory $UnitPricesCopyWith(UnitPrices value, $Res Function(UnitPrices) _then) = _$UnitPricesCopyWithImpl;
@useResult
$Res call({
 Unit unit, double price
});



}
/// @nodoc
class _$UnitPricesCopyWithImpl<$Res>
    implements $UnitPricesCopyWith<$Res> {
  _$UnitPricesCopyWithImpl(this._self, this._then);

  final UnitPrices _self;
  final $Res Function(UnitPrices) _then;

/// Create a copy of UnitPrices
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? unit = null,Object? price = null,}) {
  return _then(_self.copyWith(
unit: null == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as Unit,price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _UnitPrices implements UnitPrices {
  const _UnitPrices({required this.unit, required this.price});
  factory _UnitPrices.fromJson(Map<String, dynamic> json) => _$UnitPricesFromJson(json);

/// Unites du referentiel (skill `metier-chantier`), identifiees par leur <b>code stable</b> dans le JSON, la base et les vecteurs de calcul :.
/// `u ml m2 m3 kg t sac l h j pj ft`. Une quantite n'existe jamais sans unite (regle 1).
@override final  Unit unit;
@override final  double price;

/// Create a copy of UnitPrices
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UnitPricesCopyWith<_UnitPrices> get copyWith => __$UnitPricesCopyWithImpl<_UnitPrices>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UnitPricesToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _UnitPrices&&(identical(other.unit, unit) || other.unit == unit)&&(identical(other.price, price) || other.price == price));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,unit,price);

@override
String toString() {
  return 'UnitPrices(unit: $unit, price: $price)';
}


}

/// @nodoc
abstract mixin class _$UnitPricesCopyWith<$Res> implements $UnitPricesCopyWith<$Res> {
  factory _$UnitPricesCopyWith(_UnitPrices value, $Res Function(_UnitPrices) _then) = __$UnitPricesCopyWithImpl;
@override @useResult
$Res call({
 Unit unit, double price
});



}
/// @nodoc
class __$UnitPricesCopyWithImpl<$Res>
    implements _$UnitPricesCopyWith<$Res> {
  __$UnitPricesCopyWithImpl(this._self, this._then);

  final _UnitPrices _self;
  final $Res Function(_UnitPrices) _then;

/// Create a copy of UnitPrices
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? unit = null,Object? price = null,}) {
  return _then(_UnitPrices(
unit: null == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as Unit,price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

// dart format on
