// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'create_payslip_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CreatePayslipRequest {

/// Personne.
 String get tierId;/// Mois payé (`AAAA-MM`).
 String get month;/// Jours d'absence (au mois), un jour = salaire / 26.
 double? get absenceDays;/// Prime en DZD.
 double? get bonus;/// Autre retenue en DZD (avance, casse…).
 double? get deduction;/// Remarque.
 String? get note;
/// Create a copy of CreatePayslipRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CreatePayslipRequestCopyWith<CreatePayslipRequest> get copyWith => _$CreatePayslipRequestCopyWithImpl<CreatePayslipRequest>(this as CreatePayslipRequest, _$identity);

  /// Serializes this CreatePayslipRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CreatePayslipRequest&&(identical(other.tierId, tierId) || other.tierId == tierId)&&(identical(other.month, month) || other.month == month)&&(identical(other.absenceDays, absenceDays) || other.absenceDays == absenceDays)&&(identical(other.bonus, bonus) || other.bonus == bonus)&&(identical(other.deduction, deduction) || other.deduction == deduction)&&(identical(other.note, note) || other.note == note));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,tierId,month,absenceDays,bonus,deduction,note);

@override
String toString() {
  return 'CreatePayslipRequest(tierId: $tierId, month: $month, absenceDays: $absenceDays, bonus: $bonus, deduction: $deduction, note: $note)';
}


}

/// @nodoc
abstract mixin class $CreatePayslipRequestCopyWith<$Res>  {
  factory $CreatePayslipRequestCopyWith(CreatePayslipRequest value, $Res Function(CreatePayslipRequest) _then) = _$CreatePayslipRequestCopyWithImpl;
@useResult
$Res call({
 String tierId, String month, double? absenceDays, double? bonus, double? deduction, String? note
});



}
/// @nodoc
class _$CreatePayslipRequestCopyWithImpl<$Res>
    implements $CreatePayslipRequestCopyWith<$Res> {
  _$CreatePayslipRequestCopyWithImpl(this._self, this._then);

  final CreatePayslipRequest _self;
  final $Res Function(CreatePayslipRequest) _then;

/// Create a copy of CreatePayslipRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? tierId = null,Object? month = null,Object? absenceDays = freezed,Object? bonus = freezed,Object? deduction = freezed,Object? note = freezed,}) {
  return _then(_self.copyWith(
tierId: null == tierId ? _self.tierId : tierId // ignore: cast_nullable_to_non_nullable
as String,month: null == month ? _self.month : month // ignore: cast_nullable_to_non_nullable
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

class _CreatePayslipRequest implements CreatePayslipRequest {
  const _CreatePayslipRequest({required this.tierId, required this.month, this.absenceDays, this.bonus, this.deduction, this.note});
  factory _CreatePayslipRequest.fromJson(Map<String, dynamic> json) => _$CreatePayslipRequestFromJson(json);

/// Personne.
@override final  String tierId;
/// Mois payé (`AAAA-MM`).
@override final  String month;
/// Jours d'absence (au mois), un jour = salaire / 26.
@override final  double? absenceDays;
/// Prime en DZD.
@override final  double? bonus;
/// Autre retenue en DZD (avance, casse…).
@override final  double? deduction;
/// Remarque.
@override final  String? note;

/// Create a copy of CreatePayslipRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CreatePayslipRequestCopyWith<_CreatePayslipRequest> get copyWith => __$CreatePayslipRequestCopyWithImpl<_CreatePayslipRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CreatePayslipRequestToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CreatePayslipRequest&&(identical(other.tierId, tierId) || other.tierId == tierId)&&(identical(other.month, month) || other.month == month)&&(identical(other.absenceDays, absenceDays) || other.absenceDays == absenceDays)&&(identical(other.bonus, bonus) || other.bonus == bonus)&&(identical(other.deduction, deduction) || other.deduction == deduction)&&(identical(other.note, note) || other.note == note));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,tierId,month,absenceDays,bonus,deduction,note);

@override
String toString() {
  return 'CreatePayslipRequest(tierId: $tierId, month: $month, absenceDays: $absenceDays, bonus: $bonus, deduction: $deduction, note: $note)';
}


}

/// @nodoc
abstract mixin class _$CreatePayslipRequestCopyWith<$Res> implements $CreatePayslipRequestCopyWith<$Res> {
  factory _$CreatePayslipRequestCopyWith(_CreatePayslipRequest value, $Res Function(_CreatePayslipRequest) _then) = __$CreatePayslipRequestCopyWithImpl;
@override @useResult
$Res call({
 String tierId, String month, double? absenceDays, double? bonus, double? deduction, String? note
});



}
/// @nodoc
class __$CreatePayslipRequestCopyWithImpl<$Res>
    implements _$CreatePayslipRequestCopyWith<$Res> {
  __$CreatePayslipRequestCopyWithImpl(this._self, this._then);

  final _CreatePayslipRequest _self;
  final $Res Function(_CreatePayslipRequest) _then;

/// Create a copy of CreatePayslipRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? tierId = null,Object? month = null,Object? absenceDays = freezed,Object? bonus = freezed,Object? deduction = freezed,Object? note = freezed,}) {
  return _then(_CreatePayslipRequest(
tierId: null == tierId ? _self.tierId : tierId // ignore: cast_nullable_to_non_nullable
as String,month: null == month ? _self.month : month // ignore: cast_nullable_to_non_nullable
as String,absenceDays: freezed == absenceDays ? _self.absenceDays : absenceDays // ignore: cast_nullable_to_non_nullable
as double?,bonus: freezed == bonus ? _self.bonus : bonus // ignore: cast_nullable_to_non_nullable
as double?,deduction: freezed == deduction ? _self.deduction : deduction // ignore: cast_nullable_to_non_nullable
as double?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
