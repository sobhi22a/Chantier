// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'cash_eligible_holders_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CashEligibleHoldersResponse {

 List<CashEligibleHolder> get items;
/// Create a copy of CashEligibleHoldersResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CashEligibleHoldersResponseCopyWith<CashEligibleHoldersResponse> get copyWith => _$CashEligibleHoldersResponseCopyWithImpl<CashEligibleHoldersResponse>(this as CashEligibleHoldersResponse, _$identity);

  /// Serializes this CashEligibleHoldersResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CashEligibleHoldersResponse&&const DeepCollectionEquality().equals(other.items, items));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(items));

@override
String toString() {
  return 'CashEligibleHoldersResponse(items: $items)';
}


}

/// @nodoc
abstract mixin class $CashEligibleHoldersResponseCopyWith<$Res>  {
  factory $CashEligibleHoldersResponseCopyWith(CashEligibleHoldersResponse value, $Res Function(CashEligibleHoldersResponse) _then) = _$CashEligibleHoldersResponseCopyWithImpl;
@useResult
$Res call({
 List<CashEligibleHolder> items
});



}
/// @nodoc
class _$CashEligibleHoldersResponseCopyWithImpl<$Res>
    implements $CashEligibleHoldersResponseCopyWith<$Res> {
  _$CashEligibleHoldersResponseCopyWithImpl(this._self, this._then);

  final CashEligibleHoldersResponse _self;
  final $Res Function(CashEligibleHoldersResponse) _then;

/// Create a copy of CashEligibleHoldersResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? items = null,}) {
  return _then(_self.copyWith(
items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<CashEligibleHolder>,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _CashEligibleHoldersResponse implements CashEligibleHoldersResponse {
  const _CashEligibleHoldersResponse({required final  List<CashEligibleHolder> items}): _items = items;
  factory _CashEligibleHoldersResponse.fromJson(Map<String, dynamic> json) => _$CashEligibleHoldersResponseFromJson(json);

 final  List<CashEligibleHolder> _items;
@override List<CashEligibleHolder> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}


/// Create a copy of CashEligibleHoldersResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CashEligibleHoldersResponseCopyWith<_CashEligibleHoldersResponse> get copyWith => __$CashEligibleHoldersResponseCopyWithImpl<_CashEligibleHoldersResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CashEligibleHoldersResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CashEligibleHoldersResponse&&const DeepCollectionEquality().equals(other._items, _items));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_items));

@override
String toString() {
  return 'CashEligibleHoldersResponse(items: $items)';
}


}

/// @nodoc
abstract mixin class _$CashEligibleHoldersResponseCopyWith<$Res> implements $CashEligibleHoldersResponseCopyWith<$Res> {
  factory _$CashEligibleHoldersResponseCopyWith(_CashEligibleHoldersResponse value, $Res Function(_CashEligibleHoldersResponse) _then) = __$CashEligibleHoldersResponseCopyWithImpl;
@override @useResult
$Res call({
 List<CashEligibleHolder> items
});



}
/// @nodoc
class __$CashEligibleHoldersResponseCopyWithImpl<$Res>
    implements _$CashEligibleHoldersResponseCopyWith<$Res> {
  __$CashEligibleHoldersResponseCopyWithImpl(this._self, this._then);

  final _CashEligibleHoldersResponse _self;
  final $Res Function(_CashEligibleHoldersResponse) _then;

/// Create a copy of CashEligibleHoldersResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? items = null,}) {
  return _then(_CashEligibleHoldersResponse(
items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<CashEligibleHolder>,
  ));
}


}

// dart format on
