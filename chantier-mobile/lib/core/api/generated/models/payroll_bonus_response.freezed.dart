// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'payroll_bonus_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PayrollBonusResponse {

 int get updatedCount;
/// Create a copy of PayrollBonusResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PayrollBonusResponseCopyWith<PayrollBonusResponse> get copyWith => _$PayrollBonusResponseCopyWithImpl<PayrollBonusResponse>(this as PayrollBonusResponse, _$identity);

  /// Serializes this PayrollBonusResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PayrollBonusResponse&&(identical(other.updatedCount, updatedCount) || other.updatedCount == updatedCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,updatedCount);

@override
String toString() {
  return 'PayrollBonusResponse(updatedCount: $updatedCount)';
}


}

/// @nodoc
abstract mixin class $PayrollBonusResponseCopyWith<$Res>  {
  factory $PayrollBonusResponseCopyWith(PayrollBonusResponse value, $Res Function(PayrollBonusResponse) _then) = _$PayrollBonusResponseCopyWithImpl;
@useResult
$Res call({
 int updatedCount
});



}
/// @nodoc
class _$PayrollBonusResponseCopyWithImpl<$Res>
    implements $PayrollBonusResponseCopyWith<$Res> {
  _$PayrollBonusResponseCopyWithImpl(this._self, this._then);

  final PayrollBonusResponse _self;
  final $Res Function(PayrollBonusResponse) _then;

/// Create a copy of PayrollBonusResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? updatedCount = null,}) {
  return _then(_self.copyWith(
updatedCount: null == updatedCount ? _self.updatedCount : updatedCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _PayrollBonusResponse implements PayrollBonusResponse {
  const _PayrollBonusResponse({required this.updatedCount});
  factory _PayrollBonusResponse.fromJson(Map<String, dynamic> json) => _$PayrollBonusResponseFromJson(json);

@override final  int updatedCount;

/// Create a copy of PayrollBonusResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PayrollBonusResponseCopyWith<_PayrollBonusResponse> get copyWith => __$PayrollBonusResponseCopyWithImpl<_PayrollBonusResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PayrollBonusResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PayrollBonusResponse&&(identical(other.updatedCount, updatedCount) || other.updatedCount == updatedCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,updatedCount);

@override
String toString() {
  return 'PayrollBonusResponse(updatedCount: $updatedCount)';
}


}

/// @nodoc
abstract mixin class _$PayrollBonusResponseCopyWith<$Res> implements $PayrollBonusResponseCopyWith<$Res> {
  factory _$PayrollBonusResponseCopyWith(_PayrollBonusResponse value, $Res Function(_PayrollBonusResponse) _then) = __$PayrollBonusResponseCopyWithImpl;
@override @useResult
$Res call({
 int updatedCount
});



}
/// @nodoc
class __$PayrollBonusResponseCopyWithImpl<$Res>
    implements _$PayrollBonusResponseCopyWith<$Res> {
  __$PayrollBonusResponseCopyWithImpl(this._self, this._then);

  final _PayrollBonusResponse _self;
  final $Res Function(_PayrollBonusResponse) _then;

/// Create a copy of PayrollBonusResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? updatedCount = null,}) {
  return _then(_PayrollBonusResponse(
updatedCount: null == updatedCount ? _self.updatedCount : updatedCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
