// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'cash_holders_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CashHoldersResponse {

 List<CashHolderResponse> get items; int get page; int get pageSize; int get totalCount; CashHolderTotals get totals;
/// Create a copy of CashHoldersResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CashHoldersResponseCopyWith<CashHoldersResponse> get copyWith => _$CashHoldersResponseCopyWithImpl<CashHoldersResponse>(this as CashHoldersResponse, _$identity);

  /// Serializes this CashHoldersResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CashHoldersResponse&&const DeepCollectionEquality().equals(other.items, items)&&(identical(other.page, page) || other.page == page)&&(identical(other.pageSize, pageSize) || other.pageSize == pageSize)&&(identical(other.totalCount, totalCount) || other.totalCount == totalCount)&&(identical(other.totals, totals) || other.totals == totals));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(items),page,pageSize,totalCount,totals);

@override
String toString() {
  return 'CashHoldersResponse(items: $items, page: $page, pageSize: $pageSize, totalCount: $totalCount, totals: $totals)';
}


}

/// @nodoc
abstract mixin class $CashHoldersResponseCopyWith<$Res>  {
  factory $CashHoldersResponseCopyWith(CashHoldersResponse value, $Res Function(CashHoldersResponse) _then) = _$CashHoldersResponseCopyWithImpl;
@useResult
$Res call({
 List<CashHolderResponse> items, int page, int pageSize, int totalCount, CashHolderTotals totals
});



}
/// @nodoc
class _$CashHoldersResponseCopyWithImpl<$Res>
    implements $CashHoldersResponseCopyWith<$Res> {
  _$CashHoldersResponseCopyWithImpl(this._self, this._then);

  final CashHoldersResponse _self;
  final $Res Function(CashHoldersResponse) _then;

/// Create a copy of CashHoldersResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? items = null,Object? page = null,Object? pageSize = null,Object? totalCount = null,Object? totals = null,}) {
  return _then(_self.copyWith(
items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<CashHolderResponse>,page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,pageSize: null == pageSize ? _self.pageSize : pageSize // ignore: cast_nullable_to_non_nullable
as int,totalCount: null == totalCount ? _self.totalCount : totalCount // ignore: cast_nullable_to_non_nullable
as int,totals: null == totals ? _self.totals : totals // ignore: cast_nullable_to_non_nullable
as CashHolderTotals,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _CashHoldersResponse implements CashHoldersResponse {
  const _CashHoldersResponse({required final  List<CashHolderResponse> items, required this.page, required this.pageSize, required this.totalCount, required this.totals}): _items = items;
  factory _CashHoldersResponse.fromJson(Map<String, dynamic> json) => _$CashHoldersResponseFromJson(json);

 final  List<CashHolderResponse> _items;
@override List<CashHolderResponse> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

@override final  int page;
@override final  int pageSize;
@override final  int totalCount;
@override final  CashHolderTotals totals;

/// Create a copy of CashHoldersResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CashHoldersResponseCopyWith<_CashHoldersResponse> get copyWith => __$CashHoldersResponseCopyWithImpl<_CashHoldersResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CashHoldersResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CashHoldersResponse&&const DeepCollectionEquality().equals(other._items, _items)&&(identical(other.page, page) || other.page == page)&&(identical(other.pageSize, pageSize) || other.pageSize == pageSize)&&(identical(other.totalCount, totalCount) || other.totalCount == totalCount)&&(identical(other.totals, totals) || other.totals == totals));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_items),page,pageSize,totalCount,totals);

@override
String toString() {
  return 'CashHoldersResponse(items: $items, page: $page, pageSize: $pageSize, totalCount: $totalCount, totals: $totals)';
}


}

/// @nodoc
abstract mixin class _$CashHoldersResponseCopyWith<$Res> implements $CashHoldersResponseCopyWith<$Res> {
  factory _$CashHoldersResponseCopyWith(_CashHoldersResponse value, $Res Function(_CashHoldersResponse) _then) = __$CashHoldersResponseCopyWithImpl;
@override @useResult
$Res call({
 List<CashHolderResponse> items, int page, int pageSize, int totalCount, CashHolderTotals totals
});



}
/// @nodoc
class __$CashHoldersResponseCopyWithImpl<$Res>
    implements _$CashHoldersResponseCopyWith<$Res> {
  __$CashHoldersResponseCopyWithImpl(this._self, this._then);

  final _CashHoldersResponse _self;
  final $Res Function(_CashHoldersResponse) _then;

/// Create a copy of CashHoldersResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? items = null,Object? page = null,Object? pageSize = null,Object? totalCount = null,Object? totals = null,}) {
  return _then(_CashHoldersResponse(
items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<CashHolderResponse>,page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,pageSize: null == pageSize ? _self.pageSize : pageSize // ignore: cast_nullable_to_non_nullable
as int,totalCount: null == totalCount ? _self.totalCount : totalCount // ignore: cast_nullable_to_non_nullable
as int,totals: null == totals ? _self.totals : totals // ignore: cast_nullable_to_non_nullable
as CashHolderTotals,
  ));
}


}

// dart format on
