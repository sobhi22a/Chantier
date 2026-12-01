// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'tier_pay_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$TierPayResponse {

 String get tierId; String get fullName;/// `null` : pas encore réglé.
 PayMode? get mode;/// Salaire mensuel (paiement au mois).
 double? get monthlySalary;/// Paiement à la tâche : tâches terminées à partir de cette date.
 DateTime? get taskPayFrom; List<PayRateResponse> get rates;/// Travaux de la personne, non payés, sans prix unitaire.
 List<MissingRateResponse> get missingRates;/// Absente tant que rien n'est réglé.
 String? get version;
/// Create a copy of TierPayResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TierPayResponseCopyWith<TierPayResponse> get copyWith => _$TierPayResponseCopyWithImpl<TierPayResponse>(this as TierPayResponse, _$identity);

  /// Serializes this TierPayResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TierPayResponse&&(identical(other.tierId, tierId) || other.tierId == tierId)&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.monthlySalary, monthlySalary) || other.monthlySalary == monthlySalary)&&(identical(other.taskPayFrom, taskPayFrom) || other.taskPayFrom == taskPayFrom)&&const DeepCollectionEquality().equals(other.rates, rates)&&const DeepCollectionEquality().equals(other.missingRates, missingRates)&&(identical(other.version, version) || other.version == version));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,tierId,fullName,mode,monthlySalary,taskPayFrom,const DeepCollectionEquality().hash(rates),const DeepCollectionEquality().hash(missingRates),version);

@override
String toString() {
  return 'TierPayResponse(tierId: $tierId, fullName: $fullName, mode: $mode, monthlySalary: $monthlySalary, taskPayFrom: $taskPayFrom, rates: $rates, missingRates: $missingRates, version: $version)';
}


}

/// @nodoc
abstract mixin class $TierPayResponseCopyWith<$Res>  {
  factory $TierPayResponseCopyWith(TierPayResponse value, $Res Function(TierPayResponse) _then) = _$TierPayResponseCopyWithImpl;
@useResult
$Res call({
 String tierId, String fullName, PayMode? mode, double? monthlySalary, DateTime? taskPayFrom, List<PayRateResponse> rates, List<MissingRateResponse> missingRates, String? version
});



}
/// @nodoc
class _$TierPayResponseCopyWithImpl<$Res>
    implements $TierPayResponseCopyWith<$Res> {
  _$TierPayResponseCopyWithImpl(this._self, this._then);

  final TierPayResponse _self;
  final $Res Function(TierPayResponse) _then;

/// Create a copy of TierPayResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? tierId = null,Object? fullName = null,Object? mode = freezed,Object? monthlySalary = freezed,Object? taskPayFrom = freezed,Object? rates = null,Object? missingRates = null,Object? version = freezed,}) {
  return _then(_self.copyWith(
tierId: null == tierId ? _self.tierId : tierId // ignore: cast_nullable_to_non_nullable
as String,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,mode: freezed == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as PayMode?,monthlySalary: freezed == monthlySalary ? _self.monthlySalary : monthlySalary // ignore: cast_nullable_to_non_nullable
as double?,taskPayFrom: freezed == taskPayFrom ? _self.taskPayFrom : taskPayFrom // ignore: cast_nullable_to_non_nullable
as DateTime?,rates: null == rates ? _self.rates : rates // ignore: cast_nullable_to_non_nullable
as List<PayRateResponse>,missingRates: null == missingRates ? _self.missingRates : missingRates // ignore: cast_nullable_to_non_nullable
as List<MissingRateResponse>,version: freezed == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _TierPayResponse implements TierPayResponse {
  const _TierPayResponse({required this.tierId, required this.fullName, required this.mode, required this.monthlySalary, required this.taskPayFrom, required final  List<PayRateResponse> rates, required final  List<MissingRateResponse> missingRates, required this.version}): _rates = rates,_missingRates = missingRates;
  factory _TierPayResponse.fromJson(Map<String, dynamic> json) => _$TierPayResponseFromJson(json);

@override final  String tierId;
@override final  String fullName;
/// `null` : pas encore réglé.
@override final  PayMode? mode;
/// Salaire mensuel (paiement au mois).
@override final  double? monthlySalary;
/// Paiement à la tâche : tâches terminées à partir de cette date.
@override final  DateTime? taskPayFrom;
 final  List<PayRateResponse> _rates;
@override List<PayRateResponse> get rates {
  if (_rates is EqualUnmodifiableListView) return _rates;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_rates);
}

/// Travaux de la personne, non payés, sans prix unitaire.
 final  List<MissingRateResponse> _missingRates;
/// Travaux de la personne, non payés, sans prix unitaire.
@override List<MissingRateResponse> get missingRates {
  if (_missingRates is EqualUnmodifiableListView) return _missingRates;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_missingRates);
}

/// Absente tant que rien n'est réglé.
@override final  String? version;

/// Create a copy of TierPayResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TierPayResponseCopyWith<_TierPayResponse> get copyWith => __$TierPayResponseCopyWithImpl<_TierPayResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TierPayResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _TierPayResponse&&(identical(other.tierId, tierId) || other.tierId == tierId)&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.monthlySalary, monthlySalary) || other.monthlySalary == monthlySalary)&&(identical(other.taskPayFrom, taskPayFrom) || other.taskPayFrom == taskPayFrom)&&const DeepCollectionEquality().equals(other._rates, _rates)&&const DeepCollectionEquality().equals(other._missingRates, _missingRates)&&(identical(other.version, version) || other.version == version));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,tierId,fullName,mode,monthlySalary,taskPayFrom,const DeepCollectionEquality().hash(_rates),const DeepCollectionEquality().hash(_missingRates),version);

@override
String toString() {
  return 'TierPayResponse(tierId: $tierId, fullName: $fullName, mode: $mode, monthlySalary: $monthlySalary, taskPayFrom: $taskPayFrom, rates: $rates, missingRates: $missingRates, version: $version)';
}


}

/// @nodoc
abstract mixin class _$TierPayResponseCopyWith<$Res> implements $TierPayResponseCopyWith<$Res> {
  factory _$TierPayResponseCopyWith(_TierPayResponse value, $Res Function(_TierPayResponse) _then) = __$TierPayResponseCopyWithImpl;
@override @useResult
$Res call({
 String tierId, String fullName, PayMode? mode, double? monthlySalary, DateTime? taskPayFrom, List<PayRateResponse> rates, List<MissingRateResponse> missingRates, String? version
});



}
/// @nodoc
class __$TierPayResponseCopyWithImpl<$Res>
    implements _$TierPayResponseCopyWith<$Res> {
  __$TierPayResponseCopyWithImpl(this._self, this._then);

  final _TierPayResponse _self;
  final $Res Function(_TierPayResponse) _then;

/// Create a copy of TierPayResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? tierId = null,Object? fullName = null,Object? mode = freezed,Object? monthlySalary = freezed,Object? taskPayFrom = freezed,Object? rates = null,Object? missingRates = null,Object? version = freezed,}) {
  return _then(_TierPayResponse(
tierId: null == tierId ? _self.tierId : tierId // ignore: cast_nullable_to_non_nullable
as String,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,mode: freezed == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as PayMode?,monthlySalary: freezed == monthlySalary ? _self.monthlySalary : monthlySalary // ignore: cast_nullable_to_non_nullable
as double?,taskPayFrom: freezed == taskPayFrom ? _self.taskPayFrom : taskPayFrom // ignore: cast_nullable_to_non_nullable
as DateTime?,rates: null == rates ? _self._rates : rates // ignore: cast_nullable_to_non_nullable
as List<PayRateResponse>,missingRates: null == missingRates ? _self._missingRates : missingRates // ignore: cast_nullable_to_non_nullable
as List<MissingRateResponse>,version: freezed == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
