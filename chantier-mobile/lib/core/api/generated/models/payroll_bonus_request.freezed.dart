// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'payroll_bonus_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PayrollBonusRequest {

/// Mois (`AAAA-MM`).
 String get month;/// Prime en DZD.
 double get amount;/// Identifiant de la saisie : le même envoi répété n'ajoute rien de plus.
 String get operationId;
/// Create a copy of PayrollBonusRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PayrollBonusRequestCopyWith<PayrollBonusRequest> get copyWith => _$PayrollBonusRequestCopyWithImpl<PayrollBonusRequest>(this as PayrollBonusRequest, _$identity);

  /// Serializes this PayrollBonusRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PayrollBonusRequest&&(identical(other.month, month) || other.month == month)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.operationId, operationId) || other.operationId == operationId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,month,amount,operationId);

@override
String toString() {
  return 'PayrollBonusRequest(month: $month, amount: $amount, operationId: $operationId)';
}


}

/// @nodoc
abstract mixin class $PayrollBonusRequestCopyWith<$Res>  {
  factory $PayrollBonusRequestCopyWith(PayrollBonusRequest value, $Res Function(PayrollBonusRequest) _then) = _$PayrollBonusRequestCopyWithImpl;
@useResult
$Res call({
 String month, double amount, String operationId
});



}
/// @nodoc
class _$PayrollBonusRequestCopyWithImpl<$Res>
    implements $PayrollBonusRequestCopyWith<$Res> {
  _$PayrollBonusRequestCopyWithImpl(this._self, this._then);

  final PayrollBonusRequest _self;
  final $Res Function(PayrollBonusRequest) _then;

/// Create a copy of PayrollBonusRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? month = null,Object? amount = null,Object? operationId = null,}) {
  return _then(_self.copyWith(
month: null == month ? _self.month : month // ignore: cast_nullable_to_non_nullable
as String,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as double,operationId: null == operationId ? _self.operationId : operationId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _PayrollBonusRequest implements PayrollBonusRequest {
  const _PayrollBonusRequest({required this.month, required this.amount, required this.operationId});
  factory _PayrollBonusRequest.fromJson(Map<String, dynamic> json) => _$PayrollBonusRequestFromJson(json);

/// Mois (`AAAA-MM`).
@override final  String month;
/// Prime en DZD.
@override final  double amount;
/// Identifiant de la saisie : le même envoi répété n'ajoute rien de plus.
@override final  String operationId;

/// Create a copy of PayrollBonusRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PayrollBonusRequestCopyWith<_PayrollBonusRequest> get copyWith => __$PayrollBonusRequestCopyWithImpl<_PayrollBonusRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PayrollBonusRequestToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PayrollBonusRequest&&(identical(other.month, month) || other.month == month)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.operationId, operationId) || other.operationId == operationId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,month,amount,operationId);

@override
String toString() {
  return 'PayrollBonusRequest(month: $month, amount: $amount, operationId: $operationId)';
}


}

/// @nodoc
abstract mixin class _$PayrollBonusRequestCopyWith<$Res> implements $PayrollBonusRequestCopyWith<$Res> {
  factory _$PayrollBonusRequestCopyWith(_PayrollBonusRequest value, $Res Function(_PayrollBonusRequest) _then) = __$PayrollBonusRequestCopyWithImpl;
@override @useResult
$Res call({
 String month, double amount, String operationId
});



}
/// @nodoc
class __$PayrollBonusRequestCopyWithImpl<$Res>
    implements _$PayrollBonusRequestCopyWith<$Res> {
  __$PayrollBonusRequestCopyWithImpl(this._self, this._then);

  final _PayrollBonusRequest _self;
  final $Res Function(_PayrollBonusRequest) _then;

/// Create a copy of PayrollBonusRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? month = null,Object? amount = null,Object? operationId = null,}) {
  return _then(_PayrollBonusRequest(
month: null == month ? _self.month : month // ignore: cast_nullable_to_non_nullable
as String,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as double,operationId: null == operationId ? _self.operationId : operationId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
