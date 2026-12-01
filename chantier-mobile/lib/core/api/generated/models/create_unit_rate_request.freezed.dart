// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'create_unit_rate_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CreateUnitRateRequest {

/// Unité.
 MeasureUnit? get unit;/// Prix d'une unité en DZD, supérieur à 0.
 double get unitPrice;
/// Create a copy of CreateUnitRateRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CreateUnitRateRequestCopyWith<CreateUnitRateRequest> get copyWith => _$CreateUnitRateRequestCopyWithImpl<CreateUnitRateRequest>(this as CreateUnitRateRequest, _$identity);

  /// Serializes this CreateUnitRateRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CreateUnitRateRequest&&(identical(other.unit, unit) || other.unit == unit)&&(identical(other.unitPrice, unitPrice) || other.unitPrice == unitPrice));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,unit,unitPrice);

@override
String toString() {
  return 'CreateUnitRateRequest(unit: $unit, unitPrice: $unitPrice)';
}


}

/// @nodoc
abstract mixin class $CreateUnitRateRequestCopyWith<$Res>  {
  factory $CreateUnitRateRequestCopyWith(CreateUnitRateRequest value, $Res Function(CreateUnitRateRequest) _then) = _$CreateUnitRateRequestCopyWithImpl;
@useResult
$Res call({
 MeasureUnit? unit, double unitPrice
});



}
/// @nodoc
class _$CreateUnitRateRequestCopyWithImpl<$Res>
    implements $CreateUnitRateRequestCopyWith<$Res> {
  _$CreateUnitRateRequestCopyWithImpl(this._self, this._then);

  final CreateUnitRateRequest _self;
  final $Res Function(CreateUnitRateRequest) _then;

/// Create a copy of CreateUnitRateRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? unit = freezed,Object? unitPrice = null,}) {
  return _then(_self.copyWith(
unit: freezed == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as MeasureUnit?,unitPrice: null == unitPrice ? _self.unitPrice : unitPrice // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _CreateUnitRateRequest implements CreateUnitRateRequest {
  const _CreateUnitRateRequest({required this.unit, required this.unitPrice});
  factory _CreateUnitRateRequest.fromJson(Map<String, dynamic> json) => _$CreateUnitRateRequestFromJson(json);

/// Unité.
@override final  MeasureUnit? unit;
/// Prix d'une unité en DZD, supérieur à 0.
@override final  double unitPrice;

/// Create a copy of CreateUnitRateRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CreateUnitRateRequestCopyWith<_CreateUnitRateRequest> get copyWith => __$CreateUnitRateRequestCopyWithImpl<_CreateUnitRateRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CreateUnitRateRequestToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CreateUnitRateRequest&&(identical(other.unit, unit) || other.unit == unit)&&(identical(other.unitPrice, unitPrice) || other.unitPrice == unitPrice));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,unit,unitPrice);

@override
String toString() {
  return 'CreateUnitRateRequest(unit: $unit, unitPrice: $unitPrice)';
}


}

/// @nodoc
abstract mixin class _$CreateUnitRateRequestCopyWith<$Res> implements $CreateUnitRateRequestCopyWith<$Res> {
  factory _$CreateUnitRateRequestCopyWith(_CreateUnitRateRequest value, $Res Function(_CreateUnitRateRequest) _then) = __$CreateUnitRateRequestCopyWithImpl;
@override @useResult
$Res call({
 MeasureUnit? unit, double unitPrice
});



}
/// @nodoc
class __$CreateUnitRateRequestCopyWithImpl<$Res>
    implements _$CreateUnitRateRequestCopyWith<$Res> {
  __$CreateUnitRateRequestCopyWithImpl(this._self, this._then);

  final _CreateUnitRateRequest _self;
  final $Res Function(_CreateUnitRateRequest) _then;

/// Create a copy of CreateUnitRateRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? unit = freezed,Object? unitPrice = null,}) {
  return _then(_CreateUnitRateRequest(
unit: freezed == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as MeasureUnit?,unitPrice: null == unitPrice ? _self.unitPrice : unitPrice // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

// dart format on
