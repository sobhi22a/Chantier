// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'set_tier_pay_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SetTierPayRequest {

/// Au mois ou à la tâche.
 PayMode? get mode;/// Version lue avec le réglage ; absente pour le premier réglage.
 String? get version;/// Salaire mensuel en DZD (au mois).
 double? get monthlySalary;/// Tâches terminées à partir de cette date (à la tâche).
 DateTime? get taskPayFrom;/// Prix unitaires (à la tâche).
 List<PayRateBody>? get rates;/// Tâches à mettre sur la fiche d'un mois (à la tâche) ; absent : aucune fiche ne change.
 TaskPaymentRequest? get payment;
/// Create a copy of SetTierPayRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SetTierPayRequestCopyWith<SetTierPayRequest> get copyWith => _$SetTierPayRequestCopyWithImpl<SetTierPayRequest>(this as SetTierPayRequest, _$identity);

  /// Serializes this SetTierPayRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SetTierPayRequest&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.version, version) || other.version == version)&&(identical(other.monthlySalary, monthlySalary) || other.monthlySalary == monthlySalary)&&(identical(other.taskPayFrom, taskPayFrom) || other.taskPayFrom == taskPayFrom)&&const DeepCollectionEquality().equals(other.rates, rates)&&(identical(other.payment, payment) || other.payment == payment));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,mode,version,monthlySalary,taskPayFrom,const DeepCollectionEquality().hash(rates),payment);

@override
String toString() {
  return 'SetTierPayRequest(mode: $mode, version: $version, monthlySalary: $monthlySalary, taskPayFrom: $taskPayFrom, rates: $rates, payment: $payment)';
}


}

/// @nodoc
abstract mixin class $SetTierPayRequestCopyWith<$Res>  {
  factory $SetTierPayRequestCopyWith(SetTierPayRequest value, $Res Function(SetTierPayRequest) _then) = _$SetTierPayRequestCopyWithImpl;
@useResult
$Res call({
 PayMode? mode, String? version, double? monthlySalary, DateTime? taskPayFrom, List<PayRateBody>? rates, TaskPaymentRequest? payment
});



}
/// @nodoc
class _$SetTierPayRequestCopyWithImpl<$Res>
    implements $SetTierPayRequestCopyWith<$Res> {
  _$SetTierPayRequestCopyWithImpl(this._self, this._then);

  final SetTierPayRequest _self;
  final $Res Function(SetTierPayRequest) _then;

/// Create a copy of SetTierPayRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? mode = freezed,Object? version = freezed,Object? monthlySalary = freezed,Object? taskPayFrom = freezed,Object? rates = freezed,Object? payment = freezed,}) {
  return _then(_self.copyWith(
mode: freezed == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as PayMode?,version: freezed == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String?,monthlySalary: freezed == monthlySalary ? _self.monthlySalary : monthlySalary // ignore: cast_nullable_to_non_nullable
as double?,taskPayFrom: freezed == taskPayFrom ? _self.taskPayFrom : taskPayFrom // ignore: cast_nullable_to_non_nullable
as DateTime?,rates: freezed == rates ? _self.rates : rates // ignore: cast_nullable_to_non_nullable
as List<PayRateBody>?,payment: freezed == payment ? _self.payment : payment // ignore: cast_nullable_to_non_nullable
as TaskPaymentRequest?,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _SetTierPayRequest implements SetTierPayRequest {
  const _SetTierPayRequest({required this.mode, this.version, this.monthlySalary, this.taskPayFrom, final  List<PayRateBody>? rates, this.payment}): _rates = rates;
  factory _SetTierPayRequest.fromJson(Map<String, dynamic> json) => _$SetTierPayRequestFromJson(json);

/// Au mois ou à la tâche.
@override final  PayMode? mode;
/// Version lue avec le réglage ; absente pour le premier réglage.
@override final  String? version;
/// Salaire mensuel en DZD (au mois).
@override final  double? monthlySalary;
/// Tâches terminées à partir de cette date (à la tâche).
@override final  DateTime? taskPayFrom;
/// Prix unitaires (à la tâche).
 final  List<PayRateBody>? _rates;
/// Prix unitaires (à la tâche).
@override List<PayRateBody>? get rates {
  final value = _rates;
  if (value == null) return null;
  if (_rates is EqualUnmodifiableListView) return _rates;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

/// Tâches à mettre sur la fiche d'un mois (à la tâche) ; absent : aucune fiche ne change.
@override final  TaskPaymentRequest? payment;

/// Create a copy of SetTierPayRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SetTierPayRequestCopyWith<_SetTierPayRequest> get copyWith => __$SetTierPayRequestCopyWithImpl<_SetTierPayRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SetTierPayRequestToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SetTierPayRequest&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.version, version) || other.version == version)&&(identical(other.monthlySalary, monthlySalary) || other.monthlySalary == monthlySalary)&&(identical(other.taskPayFrom, taskPayFrom) || other.taskPayFrom == taskPayFrom)&&const DeepCollectionEquality().equals(other._rates, _rates)&&(identical(other.payment, payment) || other.payment == payment));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,mode,version,monthlySalary,taskPayFrom,const DeepCollectionEquality().hash(_rates),payment);

@override
String toString() {
  return 'SetTierPayRequest(mode: $mode, version: $version, monthlySalary: $monthlySalary, taskPayFrom: $taskPayFrom, rates: $rates, payment: $payment)';
}


}

/// @nodoc
abstract mixin class _$SetTierPayRequestCopyWith<$Res> implements $SetTierPayRequestCopyWith<$Res> {
  factory _$SetTierPayRequestCopyWith(_SetTierPayRequest value, $Res Function(_SetTierPayRequest) _then) = __$SetTierPayRequestCopyWithImpl;
@override @useResult
$Res call({
 PayMode? mode, String? version, double? monthlySalary, DateTime? taskPayFrom, List<PayRateBody>? rates, TaskPaymentRequest? payment
});



}
/// @nodoc
class __$SetTierPayRequestCopyWithImpl<$Res>
    implements _$SetTierPayRequestCopyWith<$Res> {
  __$SetTierPayRequestCopyWithImpl(this._self, this._then);

  final _SetTierPayRequest _self;
  final $Res Function(_SetTierPayRequest) _then;

/// Create a copy of SetTierPayRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? mode = freezed,Object? version = freezed,Object? monthlySalary = freezed,Object? taskPayFrom = freezed,Object? rates = freezed,Object? payment = freezed,}) {
  return _then(_SetTierPayRequest(
mode: freezed == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as PayMode?,version: freezed == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String?,monthlySalary: freezed == monthlySalary ? _self.monthlySalary : monthlySalary // ignore: cast_nullable_to_non_nullable
as double?,taskPayFrom: freezed == taskPayFrom ? _self.taskPayFrom : taskPayFrom // ignore: cast_nullable_to_non_nullable
as DateTime?,rates: freezed == rates ? _self._rates : rates // ignore: cast_nullable_to_non_nullable
as List<PayRateBody>?,payment: freezed == payment ? _self.payment : payment // ignore: cast_nullable_to_non_nullable
as TaskPaymentRequest?,
  ));
}


}

// dart format on
