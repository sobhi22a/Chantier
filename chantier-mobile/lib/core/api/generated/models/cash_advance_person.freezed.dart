// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'cash_advance_person.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CashAdvancePerson {

 String get tierId; String get fullName; double get total; double get rejectedTotal; List<CashAdvanceSite> get sites;
/// Create a copy of CashAdvancePerson
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CashAdvancePersonCopyWith<CashAdvancePerson> get copyWith => _$CashAdvancePersonCopyWithImpl<CashAdvancePerson>(this as CashAdvancePerson, _$identity);

  /// Serializes this CashAdvancePerson to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CashAdvancePerson&&(identical(other.tierId, tierId) || other.tierId == tierId)&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.total, total) || other.total == total)&&(identical(other.rejectedTotal, rejectedTotal) || other.rejectedTotal == rejectedTotal)&&const DeepCollectionEquality().equals(other.sites, sites));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,tierId,fullName,total,rejectedTotal,const DeepCollectionEquality().hash(sites));

@override
String toString() {
  return 'CashAdvancePerson(tierId: $tierId, fullName: $fullName, total: $total, rejectedTotal: $rejectedTotal, sites: $sites)';
}


}

/// @nodoc
abstract mixin class $CashAdvancePersonCopyWith<$Res>  {
  factory $CashAdvancePersonCopyWith(CashAdvancePerson value, $Res Function(CashAdvancePerson) _then) = _$CashAdvancePersonCopyWithImpl;
@useResult
$Res call({
 String tierId, String fullName, double total, double rejectedTotal, List<CashAdvanceSite> sites
});



}
/// @nodoc
class _$CashAdvancePersonCopyWithImpl<$Res>
    implements $CashAdvancePersonCopyWith<$Res> {
  _$CashAdvancePersonCopyWithImpl(this._self, this._then);

  final CashAdvancePerson _self;
  final $Res Function(CashAdvancePerson) _then;

/// Create a copy of CashAdvancePerson
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? tierId = null,Object? fullName = null,Object? total = null,Object? rejectedTotal = null,Object? sites = null,}) {
  return _then(_self.copyWith(
tierId: null == tierId ? _self.tierId : tierId // ignore: cast_nullable_to_non_nullable
as String,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as double,rejectedTotal: null == rejectedTotal ? _self.rejectedTotal : rejectedTotal // ignore: cast_nullable_to_non_nullable
as double,sites: null == sites ? _self.sites : sites // ignore: cast_nullable_to_non_nullable
as List<CashAdvanceSite>,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _CashAdvancePerson implements CashAdvancePerson {
  const _CashAdvancePerson({required this.tierId, required this.fullName, required this.total, required this.rejectedTotal, required final  List<CashAdvanceSite> sites}): _sites = sites;
  factory _CashAdvancePerson.fromJson(Map<String, dynamic> json) => _$CashAdvancePersonFromJson(json);

@override final  String tierId;
@override final  String fullName;
@override final  double total;
@override final  double rejectedTotal;
 final  List<CashAdvanceSite> _sites;
@override List<CashAdvanceSite> get sites {
  if (_sites is EqualUnmodifiableListView) return _sites;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_sites);
}


/// Create a copy of CashAdvancePerson
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CashAdvancePersonCopyWith<_CashAdvancePerson> get copyWith => __$CashAdvancePersonCopyWithImpl<_CashAdvancePerson>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CashAdvancePersonToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CashAdvancePerson&&(identical(other.tierId, tierId) || other.tierId == tierId)&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.total, total) || other.total == total)&&(identical(other.rejectedTotal, rejectedTotal) || other.rejectedTotal == rejectedTotal)&&const DeepCollectionEquality().equals(other._sites, _sites));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,tierId,fullName,total,rejectedTotal,const DeepCollectionEquality().hash(_sites));

@override
String toString() {
  return 'CashAdvancePerson(tierId: $tierId, fullName: $fullName, total: $total, rejectedTotal: $rejectedTotal, sites: $sites)';
}


}

/// @nodoc
abstract mixin class _$CashAdvancePersonCopyWith<$Res> implements $CashAdvancePersonCopyWith<$Res> {
  factory _$CashAdvancePersonCopyWith(_CashAdvancePerson value, $Res Function(_CashAdvancePerson) _then) = __$CashAdvancePersonCopyWithImpl;
@override @useResult
$Res call({
 String tierId, String fullName, double total, double rejectedTotal, List<CashAdvanceSite> sites
});



}
/// @nodoc
class __$CashAdvancePersonCopyWithImpl<$Res>
    implements _$CashAdvancePersonCopyWith<$Res> {
  __$CashAdvancePersonCopyWithImpl(this._self, this._then);

  final _CashAdvancePerson _self;
  final $Res Function(_CashAdvancePerson) _then;

/// Create a copy of CashAdvancePerson
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? tierId = null,Object? fullName = null,Object? total = null,Object? rejectedTotal = null,Object? sites = null,}) {
  return _then(_CashAdvancePerson(
tierId: null == tierId ? _self.tierId : tierId // ignore: cast_nullable_to_non_nullable
as String,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as double,rejectedTotal: null == rejectedTotal ? _self.rejectedTotal : rejectedTotal // ignore: cast_nullable_to_non_nullable
as double,sites: null == sites ? _self._sites : sites // ignore: cast_nullable_to_non_nullable
as List<CashAdvanceSite>,
  ));
}


}

// dart format on
