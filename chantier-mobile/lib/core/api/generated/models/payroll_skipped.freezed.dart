// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'payroll_skipped.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PayrollSkipped {

 String get tierId; String get fullName; PayrollSkipReason get reason;
/// Create a copy of PayrollSkipped
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PayrollSkippedCopyWith<PayrollSkipped> get copyWith => _$PayrollSkippedCopyWithImpl<PayrollSkipped>(this as PayrollSkipped, _$identity);

  /// Serializes this PayrollSkipped to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PayrollSkipped&&(identical(other.tierId, tierId) || other.tierId == tierId)&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.reason, reason) || other.reason == reason));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,tierId,fullName,reason);

@override
String toString() {
  return 'PayrollSkipped(tierId: $tierId, fullName: $fullName, reason: $reason)';
}


}

/// @nodoc
abstract mixin class $PayrollSkippedCopyWith<$Res>  {
  factory $PayrollSkippedCopyWith(PayrollSkipped value, $Res Function(PayrollSkipped) _then) = _$PayrollSkippedCopyWithImpl;
@useResult
$Res call({
 String tierId, String fullName, PayrollSkipReason reason
});



}
/// @nodoc
class _$PayrollSkippedCopyWithImpl<$Res>
    implements $PayrollSkippedCopyWith<$Res> {
  _$PayrollSkippedCopyWithImpl(this._self, this._then);

  final PayrollSkipped _self;
  final $Res Function(PayrollSkipped) _then;

/// Create a copy of PayrollSkipped
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? tierId = null,Object? fullName = null,Object? reason = null,}) {
  return _then(_self.copyWith(
tierId: null == tierId ? _self.tierId : tierId // ignore: cast_nullable_to_non_nullable
as String,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as PayrollSkipReason,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _PayrollSkipped implements PayrollSkipped {
  const _PayrollSkipped({required this.tierId, required this.fullName, required this.reason});
  factory _PayrollSkipped.fromJson(Map<String, dynamic> json) => _$PayrollSkippedFromJson(json);

@override final  String tierId;
@override final  String fullName;
@override final  PayrollSkipReason reason;

/// Create a copy of PayrollSkipped
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PayrollSkippedCopyWith<_PayrollSkipped> get copyWith => __$PayrollSkippedCopyWithImpl<_PayrollSkipped>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PayrollSkippedToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PayrollSkipped&&(identical(other.tierId, tierId) || other.tierId == tierId)&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.reason, reason) || other.reason == reason));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,tierId,fullName,reason);

@override
String toString() {
  return 'PayrollSkipped(tierId: $tierId, fullName: $fullName, reason: $reason)';
}


}

/// @nodoc
abstract mixin class _$PayrollSkippedCopyWith<$Res> implements $PayrollSkippedCopyWith<$Res> {
  factory _$PayrollSkippedCopyWith(_PayrollSkipped value, $Res Function(_PayrollSkipped) _then) = __$PayrollSkippedCopyWithImpl;
@override @useResult
$Res call({
 String tierId, String fullName, PayrollSkipReason reason
});



}
/// @nodoc
class __$PayrollSkippedCopyWithImpl<$Res>
    implements _$PayrollSkippedCopyWith<$Res> {
  __$PayrollSkippedCopyWithImpl(this._self, this._then);

  final _PayrollSkipped _self;
  final $Res Function(_PayrollSkipped) _then;

/// Create a copy of PayrollSkipped
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? tierId = null,Object? fullName = null,Object? reason = null,}) {
  return _then(_PayrollSkipped(
tierId: null == tierId ? _self.tierId : tierId // ignore: cast_nullable_to_non_nullable
as String,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as PayrollSkipReason,
  ));
}


}

// dart format on
