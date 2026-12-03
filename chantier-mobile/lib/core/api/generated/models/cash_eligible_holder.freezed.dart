// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'cash_eligible_holder.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CashEligibleHolder {

 String get userId; String get fullName; List<CashSiteRef> get sites;
/// Create a copy of CashEligibleHolder
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CashEligibleHolderCopyWith<CashEligibleHolder> get copyWith => _$CashEligibleHolderCopyWithImpl<CashEligibleHolder>(this as CashEligibleHolder, _$identity);

  /// Serializes this CashEligibleHolder to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CashEligibleHolder&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.fullName, fullName) || other.fullName == fullName)&&const DeepCollectionEquality().equals(other.sites, sites));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,userId,fullName,const DeepCollectionEquality().hash(sites));

@override
String toString() {
  return 'CashEligibleHolder(userId: $userId, fullName: $fullName, sites: $sites)';
}


}

/// @nodoc
abstract mixin class $CashEligibleHolderCopyWith<$Res>  {
  factory $CashEligibleHolderCopyWith(CashEligibleHolder value, $Res Function(CashEligibleHolder) _then) = _$CashEligibleHolderCopyWithImpl;
@useResult
$Res call({
 String userId, String fullName, List<CashSiteRef> sites
});



}
/// @nodoc
class _$CashEligibleHolderCopyWithImpl<$Res>
    implements $CashEligibleHolderCopyWith<$Res> {
  _$CashEligibleHolderCopyWithImpl(this._self, this._then);

  final CashEligibleHolder _self;
  final $Res Function(CashEligibleHolder) _then;

/// Create a copy of CashEligibleHolder
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? userId = null,Object? fullName = null,Object? sites = null,}) {
  return _then(_self.copyWith(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,sites: null == sites ? _self.sites : sites // ignore: cast_nullable_to_non_nullable
as List<CashSiteRef>,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _CashEligibleHolder implements CashEligibleHolder {
  const _CashEligibleHolder({required this.userId, required this.fullName, required final  List<CashSiteRef> sites}): _sites = sites;
  factory _CashEligibleHolder.fromJson(Map<String, dynamic> json) => _$CashEligibleHolderFromJson(json);

@override final  String userId;
@override final  String fullName;
 final  List<CashSiteRef> _sites;
@override List<CashSiteRef> get sites {
  if (_sites is EqualUnmodifiableListView) return _sites;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_sites);
}


/// Create a copy of CashEligibleHolder
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CashEligibleHolderCopyWith<_CashEligibleHolder> get copyWith => __$CashEligibleHolderCopyWithImpl<_CashEligibleHolder>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CashEligibleHolderToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CashEligibleHolder&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.fullName, fullName) || other.fullName == fullName)&&const DeepCollectionEquality().equals(other._sites, _sites));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,userId,fullName,const DeepCollectionEquality().hash(_sites));

@override
String toString() {
  return 'CashEligibleHolder(userId: $userId, fullName: $fullName, sites: $sites)';
}


}

/// @nodoc
abstract mixin class _$CashEligibleHolderCopyWith<$Res> implements $CashEligibleHolderCopyWith<$Res> {
  factory _$CashEligibleHolderCopyWith(_CashEligibleHolder value, $Res Function(_CashEligibleHolder) _then) = __$CashEligibleHolderCopyWithImpl;
@override @useResult
$Res call({
 String userId, String fullName, List<CashSiteRef> sites
});



}
/// @nodoc
class __$CashEligibleHolderCopyWithImpl<$Res>
    implements _$CashEligibleHolderCopyWith<$Res> {
  __$CashEligibleHolderCopyWithImpl(this._self, this._then);

  final _CashEligibleHolder _self;
  final $Res Function(_CashEligibleHolder) _then;

/// Create a copy of CashEligibleHolder
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? userId = null,Object? fullName = null,Object? sites = null,}) {
  return _then(_CashEligibleHolder(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,sites: null == sites ? _self._sites : sites // ignore: cast_nullable_to_non_nullable
as List<CashSiteRef>,
  ));
}


}

// dart format on
