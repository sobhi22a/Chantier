// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'pay_rate_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PayRateResponse {

 String get tradeId; String get tradeNameFr; String? get tradeNameAr; MeasureUnit get unit; double get unitPrice;
/// Create a copy of PayRateResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PayRateResponseCopyWith<PayRateResponse> get copyWith => _$PayRateResponseCopyWithImpl<PayRateResponse>(this as PayRateResponse, _$identity);

  /// Serializes this PayRateResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PayRateResponse&&(identical(other.tradeId, tradeId) || other.tradeId == tradeId)&&(identical(other.tradeNameFr, tradeNameFr) || other.tradeNameFr == tradeNameFr)&&(identical(other.tradeNameAr, tradeNameAr) || other.tradeNameAr == tradeNameAr)&&(identical(other.unit, unit) || other.unit == unit)&&(identical(other.unitPrice, unitPrice) || other.unitPrice == unitPrice));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,tradeId,tradeNameFr,tradeNameAr,unit,unitPrice);

@override
String toString() {
  return 'PayRateResponse(tradeId: $tradeId, tradeNameFr: $tradeNameFr, tradeNameAr: $tradeNameAr, unit: $unit, unitPrice: $unitPrice)';
}


}

/// @nodoc
abstract mixin class $PayRateResponseCopyWith<$Res>  {
  factory $PayRateResponseCopyWith(PayRateResponse value, $Res Function(PayRateResponse) _then) = _$PayRateResponseCopyWithImpl;
@useResult
$Res call({
 String tradeId, String tradeNameFr, String? tradeNameAr, MeasureUnit unit, double unitPrice
});



}
/// @nodoc
class _$PayRateResponseCopyWithImpl<$Res>
    implements $PayRateResponseCopyWith<$Res> {
  _$PayRateResponseCopyWithImpl(this._self, this._then);

  final PayRateResponse _self;
  final $Res Function(PayRateResponse) _then;

/// Create a copy of PayRateResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? tradeId = null,Object? tradeNameFr = null,Object? tradeNameAr = freezed,Object? unit = null,Object? unitPrice = null,}) {
  return _then(_self.copyWith(
tradeId: null == tradeId ? _self.tradeId : tradeId // ignore: cast_nullable_to_non_nullable
as String,tradeNameFr: null == tradeNameFr ? _self.tradeNameFr : tradeNameFr // ignore: cast_nullable_to_non_nullable
as String,tradeNameAr: freezed == tradeNameAr ? _self.tradeNameAr : tradeNameAr // ignore: cast_nullable_to_non_nullable
as String?,unit: null == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as MeasureUnit,unitPrice: null == unitPrice ? _self.unitPrice : unitPrice // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _PayRateResponse implements PayRateResponse {
  const _PayRateResponse({required this.tradeId, required this.tradeNameFr, required this.tradeNameAr, required this.unit, required this.unitPrice});
  factory _PayRateResponse.fromJson(Map<String, dynamic> json) => _$PayRateResponseFromJson(json);

@override final  String tradeId;
@override final  String tradeNameFr;
@override final  String? tradeNameAr;
@override final  MeasureUnit unit;
@override final  double unitPrice;

/// Create a copy of PayRateResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PayRateResponseCopyWith<_PayRateResponse> get copyWith => __$PayRateResponseCopyWithImpl<_PayRateResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PayRateResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PayRateResponse&&(identical(other.tradeId, tradeId) || other.tradeId == tradeId)&&(identical(other.tradeNameFr, tradeNameFr) || other.tradeNameFr == tradeNameFr)&&(identical(other.tradeNameAr, tradeNameAr) || other.tradeNameAr == tradeNameAr)&&(identical(other.unit, unit) || other.unit == unit)&&(identical(other.unitPrice, unitPrice) || other.unitPrice == unitPrice));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,tradeId,tradeNameFr,tradeNameAr,unit,unitPrice);

@override
String toString() {
  return 'PayRateResponse(tradeId: $tradeId, tradeNameFr: $tradeNameFr, tradeNameAr: $tradeNameAr, unit: $unit, unitPrice: $unitPrice)';
}


}

/// @nodoc
abstract mixin class _$PayRateResponseCopyWith<$Res> implements $PayRateResponseCopyWith<$Res> {
  factory _$PayRateResponseCopyWith(_PayRateResponse value, $Res Function(_PayRateResponse) _then) = __$PayRateResponseCopyWithImpl;
@override @useResult
$Res call({
 String tradeId, String tradeNameFr, String? tradeNameAr, MeasureUnit unit, double unitPrice
});



}
/// @nodoc
class __$PayRateResponseCopyWithImpl<$Res>
    implements _$PayRateResponseCopyWith<$Res> {
  __$PayRateResponseCopyWithImpl(this._self, this._then);

  final _PayRateResponse _self;
  final $Res Function(_PayRateResponse) _then;

/// Create a copy of PayRateResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? tradeId = null,Object? tradeNameFr = null,Object? tradeNameAr = freezed,Object? unit = null,Object? unitPrice = null,}) {
  return _then(_PayRateResponse(
tradeId: null == tradeId ? _self.tradeId : tradeId // ignore: cast_nullable_to_non_nullable
as String,tradeNameFr: null == tradeNameFr ? _self.tradeNameFr : tradeNameFr // ignore: cast_nullable_to_non_nullable
as String,tradeNameAr: freezed == tradeNameAr ? _self.tradeNameAr : tradeNameAr // ignore: cast_nullable_to_non_nullable
as String?,unit: null == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as MeasureUnit,unitPrice: null == unitPrice ? _self.unitPrice : unitPrice // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

// dart format on
