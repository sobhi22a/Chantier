// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'unit_rate_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$UnitRateResponse {

 String get id; MeasureUnit get unit; double get unitPrice; String get version;
/// Create a copy of UnitRateResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UnitRateResponseCopyWith<UnitRateResponse> get copyWith => _$UnitRateResponseCopyWithImpl<UnitRateResponse>(this as UnitRateResponse, _$identity);

  /// Serializes this UnitRateResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UnitRateResponse&&(identical(other.id, id) || other.id == id)&&(identical(other.unit, unit) || other.unit == unit)&&(identical(other.unitPrice, unitPrice) || other.unitPrice == unitPrice)&&(identical(other.version, version) || other.version == version));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,unit,unitPrice,version);

@override
String toString() {
  return 'UnitRateResponse(id: $id, unit: $unit, unitPrice: $unitPrice, version: $version)';
}


}

/// @nodoc
abstract mixin class $UnitRateResponseCopyWith<$Res>  {
  factory $UnitRateResponseCopyWith(UnitRateResponse value, $Res Function(UnitRateResponse) _then) = _$UnitRateResponseCopyWithImpl;
@useResult
$Res call({
 String id, MeasureUnit unit, double unitPrice, String version
});



}
/// @nodoc
class _$UnitRateResponseCopyWithImpl<$Res>
    implements $UnitRateResponseCopyWith<$Res> {
  _$UnitRateResponseCopyWithImpl(this._self, this._then);

  final UnitRateResponse _self;
  final $Res Function(UnitRateResponse) _then;

/// Create a copy of UnitRateResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? unit = null,Object? unitPrice = null,Object? version = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,unit: null == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as MeasureUnit,unitPrice: null == unitPrice ? _self.unitPrice : unitPrice // ignore: cast_nullable_to_non_nullable
as double,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _UnitRateResponse implements UnitRateResponse {
  const _UnitRateResponse({required this.id, required this.unit, required this.unitPrice, required this.version});
  factory _UnitRateResponse.fromJson(Map<String, dynamic> json) => _$UnitRateResponseFromJson(json);

@override final  String id;
@override final  MeasureUnit unit;
@override final  double unitPrice;
@override final  String version;

/// Create a copy of UnitRateResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UnitRateResponseCopyWith<_UnitRateResponse> get copyWith => __$UnitRateResponseCopyWithImpl<_UnitRateResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UnitRateResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _UnitRateResponse&&(identical(other.id, id) || other.id == id)&&(identical(other.unit, unit) || other.unit == unit)&&(identical(other.unitPrice, unitPrice) || other.unitPrice == unitPrice)&&(identical(other.version, version) || other.version == version));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,unit,unitPrice,version);

@override
String toString() {
  return 'UnitRateResponse(id: $id, unit: $unit, unitPrice: $unitPrice, version: $version)';
}


}

/// @nodoc
abstract mixin class _$UnitRateResponseCopyWith<$Res> implements $UnitRateResponseCopyWith<$Res> {
  factory _$UnitRateResponseCopyWith(_UnitRateResponse value, $Res Function(_UnitRateResponse) _then) = __$UnitRateResponseCopyWithImpl;
@override @useResult
$Res call({
 String id, MeasureUnit unit, double unitPrice, String version
});



}
/// @nodoc
class __$UnitRateResponseCopyWithImpl<$Res>
    implements _$UnitRateResponseCopyWith<$Res> {
  __$UnitRateResponseCopyWithImpl(this._self, this._then);

  final _UnitRateResponse _self;
  final $Res Function(_UnitRateResponse) _then;

/// Create a copy of UnitRateResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? unit = null,Object? unitPrice = null,Object? version = null,}) {
  return _then(_UnitRateResponse(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,unit: null == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as MeasureUnit,unitPrice: null == unitPrice ? _self.unitPrice : unitPrice // ignore: cast_nullable_to_non_nullable
as double,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
