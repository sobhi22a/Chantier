// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'update_payslip_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$UpdatePayslipRequest {

/// Version lue avec la fiche.
 String get version;/// Jours d'absence.
 double? get absenceDays;/// Prime.
 double? get bonus;/// Autre retenue.
 double? get deduction;/// Remarque.
 String? get note;
/// Create a copy of UpdatePayslipRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UpdatePayslipRequestCopyWith<UpdatePayslipRequest> get copyWith => _$UpdatePayslipRequestCopyWithImpl<UpdatePayslipRequest>(this as UpdatePayslipRequest, _$identity);

  /// Serializes this UpdatePayslipRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UpdatePayslipRequest&&(identical(other.version, version) || other.version == version)&&(identical(other.absenceDays, absenceDays) || other.absenceDays == absenceDays)&&(identical(other.bonus, bonus) || other.bonus == bonus)&&(identical(other.deduction, deduction) || other.deduction == deduction)&&(identical(other.note, note) || other.note == note));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,version,absenceDays,bonus,deduction,note);

@override
String toString() {
  return 'UpdatePayslipRequest(version: $version, absenceDays: $absenceDays, bonus: $bonus, deduction: $deduction, note: $note)';
}


}

/// @nodoc
abstract mixin class $UpdatePayslipRequestCopyWith<$Res>  {
  factory $UpdatePayslipRequestCopyWith(UpdatePayslipRequest value, $Res Function(UpdatePayslipRequest) _then) = _$UpdatePayslipRequestCopyWithImpl;
@useResult
$Res call({
 String version, double? absenceDays, double? bonus, double? deduction, String? note
});



}
/// @nodoc
class _$UpdatePayslipRequestCopyWithImpl<$Res>
    implements $UpdatePayslipRequestCopyWith<$Res> {
  _$UpdatePayslipRequestCopyWithImpl(this._self, this._then);

  final UpdatePayslipRequest _self;
  final $Res Function(UpdatePayslipRequest) _then;

/// Create a copy of UpdatePayslipRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? version = null,Object? absenceDays = freezed,Object? bonus = freezed,Object? deduction = freezed,Object? note = freezed,}) {
  return _then(_self.copyWith(
version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,absenceDays: freezed == absenceDays ? _self.absenceDays : absenceDays // ignore: cast_nullable_to_non_nullable
as double?,bonus: freezed == bonus ? _self.bonus : bonus // ignore: cast_nullable_to_non_nullable
as double?,deduction: freezed == deduction ? _self.deduction : deduction // ignore: cast_nullable_to_non_nullable
as double?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _UpdatePayslipRequest implements UpdatePayslipRequest {
  const _UpdatePayslipRequest({required this.version, this.absenceDays, this.bonus, this.deduction, this.note});
  factory _UpdatePayslipRequest.fromJson(Map<String, dynamic> json) => _$UpdatePayslipRequestFromJson(json);

/// Version lue avec la fiche.
@override final  String version;
/// Jours d'absence.
@override final  double? absenceDays;
/// Prime.
@override final  double? bonus;
/// Autre retenue.
@override final  double? deduction;
/// Remarque.
@override final  String? note;

/// Create a copy of UpdatePayslipRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UpdatePayslipRequestCopyWith<_UpdatePayslipRequest> get copyWith => __$UpdatePayslipRequestCopyWithImpl<_UpdatePayslipRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UpdatePayslipRequestToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _UpdatePayslipRequest&&(identical(other.version, version) || other.version == version)&&(identical(other.absenceDays, absenceDays) || other.absenceDays == absenceDays)&&(identical(other.bonus, bonus) || other.bonus == bonus)&&(identical(other.deduction, deduction) || other.deduction == deduction)&&(identical(other.note, note) || other.note == note));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,version,absenceDays,bonus,deduction,note);

@override
String toString() {
  return 'UpdatePayslipRequest(version: $version, absenceDays: $absenceDays, bonus: $bonus, deduction: $deduction, note: $note)';
}


}

/// @nodoc
abstract mixin class _$UpdatePayslipRequestCopyWith<$Res> implements $UpdatePayslipRequestCopyWith<$Res> {
  factory _$UpdatePayslipRequestCopyWith(_UpdatePayslipRequest value, $Res Function(_UpdatePayslipRequest) _then) = __$UpdatePayslipRequestCopyWithImpl;
@override @useResult
$Res call({
 String version, double? absenceDays, double? bonus, double? deduction, String? note
});



}
/// @nodoc
class __$UpdatePayslipRequestCopyWithImpl<$Res>
    implements _$UpdatePayslipRequestCopyWith<$Res> {
  __$UpdatePayslipRequestCopyWithImpl(this._self, this._then);

  final _UpdatePayslipRequest _self;
  final $Res Function(_UpdatePayslipRequest) _then;

/// Create a copy of UpdatePayslipRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? version = null,Object? absenceDays = freezed,Object? bonus = freezed,Object? deduction = freezed,Object? note = freezed,}) {
  return _then(_UpdatePayslipRequest(
version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,absenceDays: freezed == absenceDays ? _self.absenceDays : absenceDays // ignore: cast_nullable_to_non_nullable
as double?,bonus: freezed == bonus ? _self.bonus : bonus // ignore: cast_nullable_to_non_nullable
as double?,deduction: freezed == deduction ? _self.deduction : deduction // ignore: cast_nullable_to_non_nullable
as double?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
