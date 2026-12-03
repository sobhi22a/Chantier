// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'paged_result_of_cash_ledger_line.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PagedResultOfCashLedgerLine {

 List<CashLedgerLine> get items; int get page; int get pageSize; int get totalCount;
/// Create a copy of PagedResultOfCashLedgerLine
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PagedResultOfCashLedgerLineCopyWith<PagedResultOfCashLedgerLine> get copyWith => _$PagedResultOfCashLedgerLineCopyWithImpl<PagedResultOfCashLedgerLine>(this as PagedResultOfCashLedgerLine, _$identity);

  /// Serializes this PagedResultOfCashLedgerLine to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PagedResultOfCashLedgerLine&&const DeepCollectionEquality().equals(other.items, items)&&(identical(other.page, page) || other.page == page)&&(identical(other.pageSize, pageSize) || other.pageSize == pageSize)&&(identical(other.totalCount, totalCount) || other.totalCount == totalCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(items),page,pageSize,totalCount);

@override
String toString() {
  return 'PagedResultOfCashLedgerLine(items: $items, page: $page, pageSize: $pageSize, totalCount: $totalCount)';
}


}

/// @nodoc
abstract mixin class $PagedResultOfCashLedgerLineCopyWith<$Res>  {
  factory $PagedResultOfCashLedgerLineCopyWith(PagedResultOfCashLedgerLine value, $Res Function(PagedResultOfCashLedgerLine) _then) = _$PagedResultOfCashLedgerLineCopyWithImpl;
@useResult
$Res call({
 List<CashLedgerLine> items, int page, int pageSize, int totalCount
});



}
/// @nodoc
class _$PagedResultOfCashLedgerLineCopyWithImpl<$Res>
    implements $PagedResultOfCashLedgerLineCopyWith<$Res> {
  _$PagedResultOfCashLedgerLineCopyWithImpl(this._self, this._then);

  final PagedResultOfCashLedgerLine _self;
  final $Res Function(PagedResultOfCashLedgerLine) _then;

/// Create a copy of PagedResultOfCashLedgerLine
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? items = null,Object? page = null,Object? pageSize = null,Object? totalCount = null,}) {
  return _then(_self.copyWith(
items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<CashLedgerLine>,page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,pageSize: null == pageSize ? _self.pageSize : pageSize // ignore: cast_nullable_to_non_nullable
as int,totalCount: null == totalCount ? _self.totalCount : totalCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _PagedResultOfCashLedgerLine implements PagedResultOfCashLedgerLine {
  const _PagedResultOfCashLedgerLine({required final  List<CashLedgerLine> items, required this.page, required this.pageSize, required this.totalCount}): _items = items;
  factory _PagedResultOfCashLedgerLine.fromJson(Map<String, dynamic> json) => _$PagedResultOfCashLedgerLineFromJson(json);

 final  List<CashLedgerLine> _items;
@override List<CashLedgerLine> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

@override final  int page;
@override final  int pageSize;
@override final  int totalCount;

/// Create a copy of PagedResultOfCashLedgerLine
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PagedResultOfCashLedgerLineCopyWith<_PagedResultOfCashLedgerLine> get copyWith => __$PagedResultOfCashLedgerLineCopyWithImpl<_PagedResultOfCashLedgerLine>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PagedResultOfCashLedgerLineToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PagedResultOfCashLedgerLine&&const DeepCollectionEquality().equals(other._items, _items)&&(identical(other.page, page) || other.page == page)&&(identical(other.pageSize, pageSize) || other.pageSize == pageSize)&&(identical(other.totalCount, totalCount) || other.totalCount == totalCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_items),page,pageSize,totalCount);

@override
String toString() {
  return 'PagedResultOfCashLedgerLine(items: $items, page: $page, pageSize: $pageSize, totalCount: $totalCount)';
}


}

/// @nodoc
abstract mixin class _$PagedResultOfCashLedgerLineCopyWith<$Res> implements $PagedResultOfCashLedgerLineCopyWith<$Res> {
  factory _$PagedResultOfCashLedgerLineCopyWith(_PagedResultOfCashLedgerLine value, $Res Function(_PagedResultOfCashLedgerLine) _then) = __$PagedResultOfCashLedgerLineCopyWithImpl;
@override @useResult
$Res call({
 List<CashLedgerLine> items, int page, int pageSize, int totalCount
});



}
/// @nodoc
class __$PagedResultOfCashLedgerLineCopyWithImpl<$Res>
    implements _$PagedResultOfCashLedgerLineCopyWith<$Res> {
  __$PagedResultOfCashLedgerLineCopyWithImpl(this._self, this._then);

  final _PagedResultOfCashLedgerLine _self;
  final $Res Function(_PagedResultOfCashLedgerLine) _then;

/// Create a copy of PagedResultOfCashLedgerLine
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? items = null,Object? page = null,Object? pageSize = null,Object? totalCount = null,}) {
  return _then(_PagedResultOfCashLedgerLine(
items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<CashLedgerLine>,page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,pageSize: null == pageSize ? _self.pageSize : pageSize // ignore: cast_nullable_to_non_nullable
as int,totalCount: null == totalCount ? _self.totalCount : totalCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
