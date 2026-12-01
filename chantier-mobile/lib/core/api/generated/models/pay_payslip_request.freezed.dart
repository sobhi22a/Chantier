// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'pay_payslip_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PayPayslipRequest {

/// Version lue : le montant payé est celui affiché.
 String get version;/// Date du paiement, jamais dans le futur.
 DateTime? get paidOn;
/// Create a copy of PayPayslipRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PayPayslipRequestCopyWith<PayPayslipRequest> get copyWith => _$PayPayslipRequestCopyWithImpl<PayPayslipRequest>(this as PayPayslipRequest, _$identity);

  /// Serializes this PayPayslipRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PayPayslipRequest&&(identical(other.version, version) || other.version == version)&&(identical(other.paidOn, paidOn) || other.paidOn == paidOn));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,version,paidOn);

@override
String toString() {
  return 'PayPayslipRequest(version: $version, paidOn: $paidOn)';
}


}

/// @nodoc
abstract mixin class $PayPayslipRequestCopyWith<$Res>  {
  factory $PayPayslipRequestCopyWith(PayPayslipRequest value, $Res Function(PayPayslipRequest) _then) = _$PayPayslipRequestCopyWithImpl;
@useResult
$Res call({
 String version, DateTime? paidOn
});



}
/// @nodoc
class _$PayPayslipRequestCopyWithImpl<$Res>
    implements $PayPayslipRequestCopyWith<$Res> {
  _$PayPayslipRequestCopyWithImpl(this._self, this._then);

  final PayPayslipRequest _self;
  final $Res Function(PayPayslipRequest) _then;

/// Create a copy of PayPayslipRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? version = null,Object? paidOn = freezed,}) {
  return _then(_self.copyWith(
version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,paidOn: freezed == paidOn ? _self.paidOn : paidOn // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _PayPayslipRequest implements PayPayslipRequest {
  const _PayPayslipRequest({required this.version, required this.paidOn});
  factory _PayPayslipRequest.fromJson(Map<String, dynamic> json) => _$PayPayslipRequestFromJson(json);

/// Version lue : le montant payé est celui affiché.
@override final  String version;
/// Date du paiement, jamais dans le futur.
@override final  DateTime? paidOn;

/// Create a copy of PayPayslipRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PayPayslipRequestCopyWith<_PayPayslipRequest> get copyWith => __$PayPayslipRequestCopyWithImpl<_PayPayslipRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PayPayslipRequestToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PayPayslipRequest&&(identical(other.version, version) || other.version == version)&&(identical(other.paidOn, paidOn) || other.paidOn == paidOn));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,version,paidOn);

@override
String toString() {
  return 'PayPayslipRequest(version: $version, paidOn: $paidOn)';
}


}

/// @nodoc
abstract mixin class _$PayPayslipRequestCopyWith<$Res> implements $PayPayslipRequestCopyWith<$Res> {
  factory _$PayPayslipRequestCopyWith(_PayPayslipRequest value, $Res Function(_PayPayslipRequest) _then) = __$PayPayslipRequestCopyWithImpl;
@override @useResult
$Res call({
 String version, DateTime? paidOn
});



}
/// @nodoc
class __$PayPayslipRequestCopyWithImpl<$Res>
    implements _$PayPayslipRequestCopyWith<$Res> {
  __$PayPayslipRequestCopyWithImpl(this._self, this._then);

  final _PayPayslipRequest _self;
  final $Res Function(_PayPayslipRequest) _then;

/// Create a copy of PayPayslipRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? version = null,Object? paidOn = freezed,}) {
  return _then(_PayPayslipRequest(
version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,paidOn: freezed == paidOn ? _self.paidOn : paidOn // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
