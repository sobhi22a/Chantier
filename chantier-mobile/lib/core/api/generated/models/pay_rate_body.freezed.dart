// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'pay_rate_body.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PayRateBody {

/// Métier.
 String get tradeId;/// Unité payée.
 MeasureUnit? get unit;/// Prix d'une unité en DZD, supérieur à 0.
 double get unitPrice;
/// Create a copy of PayRateBody
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PayRateBodyCopyWith<PayRateBody> get copyWith => _$PayRateBodyCopyWithImpl<PayRateBody>(this as PayRateBody, _$identity);

  /// Serializes this PayRateBody to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PayRateBody&&(identical(other.tradeId, tradeId) || other.tradeId == tradeId)&&(identical(other.unit, unit) || other.unit == unit)&&(identical(other.unitPrice, unitPrice) || other.unitPrice == unitPrice));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,tradeId,unit,unitPrice);

@override
String toString() {
  return 'PayRateBody(tradeId: $tradeId, unit: $unit, unitPrice: $unitPrice)';
}


}

/// @nodoc
abstract mixin class $PayRateBodyCopyWith<$Res>  {
  factory $PayRateBodyCopyWith(PayRateBody value, $Res Function(PayRateBody) _then) = _$PayRateBodyCopyWithImpl;
@useResult
$Res call({
 String tradeId, MeasureUnit? unit, double unitPrice
});



}
/// @nodoc
class _$PayRateBodyCopyWithImpl<$Res>
    implements $PayRateBodyCopyWith<$Res> {
  _$PayRateBodyCopyWithImpl(this._self, this._then);

  final PayRateBody _self;
  final $Res Function(PayRateBody) _then;

/// Create a copy of PayRateBody
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? tradeId = null,Object? unit = freezed,Object? unitPrice = null,}) {
  return _then(_self.copyWith(
tradeId: null == tradeId ? _self.tradeId : tradeId // ignore: cast_nullable_to_non_nullable
as String,unit: freezed == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as MeasureUnit?,unitPrice: null == unitPrice ? _self.unitPrice : unitPrice // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _PayRateBody implements PayRateBody {
  const _PayRateBody({required this.tradeId, required this.unit, required this.unitPrice});
  factory _PayRateBody.fromJson(Map<String, dynamic> json) => _$PayRateBodyFromJson(json);

/// Métier.
@override final  String tradeId;
/// Unité payée.
@override final  MeasureUnit? unit;
/// Prix d'une unité en DZD, supérieur à 0.
@override final  double unitPrice;

/// Create a copy of PayRateBody
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PayRateBodyCopyWith<_PayRateBody> get copyWith => __$PayRateBodyCopyWithImpl<_PayRateBody>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PayRateBodyToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PayRateBody&&(identical(other.tradeId, tradeId) || other.tradeId == tradeId)&&(identical(other.unit, unit) || other.unit == unit)&&(identical(other.unitPrice, unitPrice) || other.unitPrice == unitPrice));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,tradeId,unit,unitPrice);

@override
String toString() {
  return 'PayRateBody(tradeId: $tradeId, unit: $unit, unitPrice: $unitPrice)';
}


}

/// @nodoc
abstract mixin class _$PayRateBodyCopyWith<$Res> implements $PayRateBodyCopyWith<$Res> {
  factory _$PayRateBodyCopyWith(_PayRateBody value, $Res Function(_PayRateBody) _then) = __$PayRateBodyCopyWithImpl;
@override @useResult
$Res call({
 String tradeId, MeasureUnit? unit, double unitPrice
});



}
/// @nodoc
class __$PayRateBodyCopyWithImpl<$Res>
    implements _$PayRateBodyCopyWith<$Res> {
  __$PayRateBodyCopyWithImpl(this._self, this._then);

  final _PayRateBody _self;
  final $Res Function(_PayRateBody) _then;

/// Create a copy of PayRateBody
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? tradeId = null,Object? unit = freezed,Object? unitPrice = null,}) {
  return _then(_PayRateBody(
tradeId: null == tradeId ? _self.tradeId : tradeId // ignore: cast_nullable_to_non_nullable
as String,unit: freezed == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as MeasureUnit?,unitPrice: null == unitPrice ? _self.unitPrice : unitPrice // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

// dart format on
