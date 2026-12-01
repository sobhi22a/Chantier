// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'generate_payroll_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$GeneratePayrollRequest {

/// Mois (`AAAA-MM`).
 String get month;
/// Create a copy of GeneratePayrollRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GeneratePayrollRequestCopyWith<GeneratePayrollRequest> get copyWith => _$GeneratePayrollRequestCopyWithImpl<GeneratePayrollRequest>(this as GeneratePayrollRequest, _$identity);

  /// Serializes this GeneratePayrollRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GeneratePayrollRequest&&(identical(other.month, month) || other.month == month));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,month);

@override
String toString() {
  return 'GeneratePayrollRequest(month: $month)';
}


}

/// @nodoc
abstract mixin class $GeneratePayrollRequestCopyWith<$Res>  {
  factory $GeneratePayrollRequestCopyWith(GeneratePayrollRequest value, $Res Function(GeneratePayrollRequest) _then) = _$GeneratePayrollRequestCopyWithImpl;
@useResult
$Res call({
 String month
});



}
/// @nodoc
class _$GeneratePayrollRequestCopyWithImpl<$Res>
    implements $GeneratePayrollRequestCopyWith<$Res> {
  _$GeneratePayrollRequestCopyWithImpl(this._self, this._then);

  final GeneratePayrollRequest _self;
  final $Res Function(GeneratePayrollRequest) _then;

/// Create a copy of GeneratePayrollRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? month = null,}) {
  return _then(_self.copyWith(
month: null == month ? _self.month : month // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _GeneratePayrollRequest implements GeneratePayrollRequest {
  const _GeneratePayrollRequest({required this.month});
  factory _GeneratePayrollRequest.fromJson(Map<String, dynamic> json) => _$GeneratePayrollRequestFromJson(json);

/// Mois (`AAAA-MM`).
@override final  String month;

/// Create a copy of GeneratePayrollRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GeneratePayrollRequestCopyWith<_GeneratePayrollRequest> get copyWith => __$GeneratePayrollRequestCopyWithImpl<_GeneratePayrollRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GeneratePayrollRequestToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _GeneratePayrollRequest&&(identical(other.month, month) || other.month == month));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,month);

@override
String toString() {
  return 'GeneratePayrollRequest(month: $month)';
}


}

/// @nodoc
abstract mixin class _$GeneratePayrollRequestCopyWith<$Res> implements $GeneratePayrollRequestCopyWith<$Res> {
  factory _$GeneratePayrollRequestCopyWith(_GeneratePayrollRequest value, $Res Function(_GeneratePayrollRequest) _then) = __$GeneratePayrollRequestCopyWithImpl;
@override @useResult
$Res call({
 String month
});



}
/// @nodoc
class __$GeneratePayrollRequestCopyWithImpl<$Res>
    implements _$GeneratePayrollRequestCopyWith<$Res> {
  __$GeneratePayrollRequestCopyWithImpl(this._self, this._then);

  final _GeneratePayrollRequest _self;
  final $Res Function(_GeneratePayrollRequest) _then;

/// Create a copy of GeneratePayrollRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? month = null,}) {
  return _then(_GeneratePayrollRequest(
month: null == month ? _self.month : month // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
