// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'cash_filters_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CashFiltersResponse {

 List<CashPersonRef> get holders; List<CashSiteRef> get sites;
/// Create a copy of CashFiltersResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CashFiltersResponseCopyWith<CashFiltersResponse> get copyWith => _$CashFiltersResponseCopyWithImpl<CashFiltersResponse>(this as CashFiltersResponse, _$identity);

  /// Serializes this CashFiltersResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CashFiltersResponse&&const DeepCollectionEquality().equals(other.holders, holders)&&const DeepCollectionEquality().equals(other.sites, sites));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(holders),const DeepCollectionEquality().hash(sites));

@override
String toString() {
  return 'CashFiltersResponse(holders: $holders, sites: $sites)';
}


}

/// @nodoc
abstract mixin class $CashFiltersResponseCopyWith<$Res>  {
  factory $CashFiltersResponseCopyWith(CashFiltersResponse value, $Res Function(CashFiltersResponse) _then) = _$CashFiltersResponseCopyWithImpl;
@useResult
$Res call({
 List<CashPersonRef> holders, List<CashSiteRef> sites
});



}
/// @nodoc
class _$CashFiltersResponseCopyWithImpl<$Res>
    implements $CashFiltersResponseCopyWith<$Res> {
  _$CashFiltersResponseCopyWithImpl(this._self, this._then);

  final CashFiltersResponse _self;
  final $Res Function(CashFiltersResponse) _then;

/// Create a copy of CashFiltersResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? holders = null,Object? sites = null,}) {
  return _then(_self.copyWith(
holders: null == holders ? _self.holders : holders // ignore: cast_nullable_to_non_nullable
as List<CashPersonRef>,sites: null == sites ? _self.sites : sites // ignore: cast_nullable_to_non_nullable
as List<CashSiteRef>,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _CashFiltersResponse implements CashFiltersResponse {
  const _CashFiltersResponse({required final  List<CashPersonRef> holders, required final  List<CashSiteRef> sites}): _holders = holders,_sites = sites;
  factory _CashFiltersResponse.fromJson(Map<String, dynamic> json) => _$CashFiltersResponseFromJson(json);

 final  List<CashPersonRef> _holders;
@override List<CashPersonRef> get holders {
  if (_holders is EqualUnmodifiableListView) return _holders;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_holders);
}

 final  List<CashSiteRef> _sites;
@override List<CashSiteRef> get sites {
  if (_sites is EqualUnmodifiableListView) return _sites;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_sites);
}


/// Create a copy of CashFiltersResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CashFiltersResponseCopyWith<_CashFiltersResponse> get copyWith => __$CashFiltersResponseCopyWithImpl<_CashFiltersResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CashFiltersResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CashFiltersResponse&&const DeepCollectionEquality().equals(other._holders, _holders)&&const DeepCollectionEquality().equals(other._sites, _sites));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_holders),const DeepCollectionEquality().hash(_sites));

@override
String toString() {
  return 'CashFiltersResponse(holders: $holders, sites: $sites)';
}


}

/// @nodoc
abstract mixin class _$CashFiltersResponseCopyWith<$Res> implements $CashFiltersResponseCopyWith<$Res> {
  factory _$CashFiltersResponseCopyWith(_CashFiltersResponse value, $Res Function(_CashFiltersResponse) _then) = __$CashFiltersResponseCopyWithImpl;
@override @useResult
$Res call({
 List<CashPersonRef> holders, List<CashSiteRef> sites
});



}
/// @nodoc
class __$CashFiltersResponseCopyWithImpl<$Res>
    implements _$CashFiltersResponseCopyWith<$Res> {
  __$CashFiltersResponseCopyWithImpl(this._self, this._then);

  final _CashFiltersResponse _self;
  final $Res Function(_CashFiltersResponse) _then;

/// Create a copy of CashFiltersResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? holders = null,Object? sites = null,}) {
  return _then(_CashFiltersResponse(
holders: null == holders ? _self._holders : holders // ignore: cast_nullable_to_non_nullable
as List<CashPersonRef>,sites: null == sites ? _self._sites : sites // ignore: cast_nullable_to_non_nullable
as List<CashSiteRef>,
  ));
}


}

// dart format on
