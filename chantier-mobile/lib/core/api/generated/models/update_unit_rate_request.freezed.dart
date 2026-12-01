// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'update_unit_rate_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$UpdateUnitRateRequest {

/// Version lue avec le prix ; une version périmée donne 409 `CONFLIT_VERSION`.
 String get version;/// Prix d'une unité en DZD, supérieur à 0.
 double get unitPrice;
/// Create a copy of UpdateUnitRateRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UpdateUnitRateRequestCopyWith<UpdateUnitRateRequest> get copyWith => _$UpdateUnitRateRequestCopyWithImpl<UpdateUnitRateRequest>(this as UpdateUnitRateRequest, _$identity);

  /// Serializes this UpdateUnitRateRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UpdateUnitRateRequest&&(identical(other.version, version) || other.version == version)&&(identical(other.unitPrice, unitPrice) || other.unitPrice == unitPrice));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,version,unitPrice);

@override
String toString() {
  return 'UpdateUnitRateRequest(version: $version, unitPrice: $unitPrice)';
}


}

/// @nodoc
abstract mixin class $UpdateUnitRateRequestCopyWith<$Res>  {
  factory $UpdateUnitRateRequestCopyWith(UpdateUnitRateRequest value, $Res Function(UpdateUnitRateRequest) _then) = _$UpdateUnitRateRequestCopyWithImpl;
@useResult
$Res call({
 String version, double unitPrice
});



}
/// @nodoc
class _$UpdateUnitRateRequestCopyWithImpl<$Res>
    implements $UpdateUnitRateRequestCopyWith<$Res> {
  _$UpdateUnitRateRequestCopyWithImpl(this._self, this._then);

  final UpdateUnitRateRequest _self;
  final $Res Function(UpdateUnitRateRequest) _then;

/// Create a copy of UpdateUnitRateRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? version = null,Object? unitPrice = null,}) {
  return _then(_self.copyWith(
version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,unitPrice: null == unitPrice ? _self.unitPrice : unitPrice // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _UpdateUnitRateRequest implements UpdateUnitRateRequest {
  const _UpdateUnitRateRequest({required this.version, required this.unitPrice});
  factory _UpdateUnitRateRequest.fromJson(Map<String, dynamic> json) => _$UpdateUnitRateRequestFromJson(json);

/// Version lue avec le prix ; une version périmée donne 409 `CONFLIT_VERSION`.
@override final  String version;
/// Prix d'une unité en DZD, supérieur à 0.
@override final  double unitPrice;

/// Create a copy of UpdateUnitRateRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UpdateUnitRateRequestCopyWith<_UpdateUnitRateRequest> get copyWith => __$UpdateUnitRateRequestCopyWithImpl<_UpdateUnitRateRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UpdateUnitRateRequestToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _UpdateUnitRateRequest&&(identical(other.version, version) || other.version == version)&&(identical(other.unitPrice, unitPrice) || other.unitPrice == unitPrice));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,version,unitPrice);

@override
String toString() {
  return 'UpdateUnitRateRequest(version: $version, unitPrice: $unitPrice)';
}


}

/// @nodoc
abstract mixin class _$UpdateUnitRateRequestCopyWith<$Res> implements $UpdateUnitRateRequestCopyWith<$Res> {
  factory _$UpdateUnitRateRequestCopyWith(_UpdateUnitRateRequest value, $Res Function(_UpdateUnitRateRequest) _then) = __$UpdateUnitRateRequestCopyWithImpl;
@override @useResult
$Res call({
 String version, double unitPrice
});



}
/// @nodoc
class __$UpdateUnitRateRequestCopyWithImpl<$Res>
    implements _$UpdateUnitRateRequestCopyWith<$Res> {
  __$UpdateUnitRateRequestCopyWithImpl(this._self, this._then);

  final _UpdateUnitRateRequest _self;
  final $Res Function(_UpdateUnitRateRequest) _then;

/// Create a copy of UpdateUnitRateRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? version = null,Object? unitPrice = null,}) {
  return _then(_UpdateUnitRateRequest(
version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,unitPrice: null == unitPrice ? _self.unitPrice : unitPrice // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

// dart format on
