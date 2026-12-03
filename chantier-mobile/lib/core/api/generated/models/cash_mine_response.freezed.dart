// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'cash_mine_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CashMineResponse {

 List<CashBoxResponse> get items; double get totalBalance;
/// Create a copy of CashMineResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CashMineResponseCopyWith<CashMineResponse> get copyWith => _$CashMineResponseCopyWithImpl<CashMineResponse>(this as CashMineResponse, _$identity);

  /// Serializes this CashMineResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CashMineResponse&&const DeepCollectionEquality().equals(other.items, items)&&(identical(other.totalBalance, totalBalance) || other.totalBalance == totalBalance));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(items),totalBalance);

@override
String toString() {
  return 'CashMineResponse(items: $items, totalBalance: $totalBalance)';
}


}

/// @nodoc
abstract mixin class $CashMineResponseCopyWith<$Res>  {
  factory $CashMineResponseCopyWith(CashMineResponse value, $Res Function(CashMineResponse) _then) = _$CashMineResponseCopyWithImpl;
@useResult
$Res call({
 List<CashBoxResponse> items, double totalBalance
});



}
/// @nodoc
class _$CashMineResponseCopyWithImpl<$Res>
    implements $CashMineResponseCopyWith<$Res> {
  _$CashMineResponseCopyWithImpl(this._self, this._then);

  final CashMineResponse _self;
  final $Res Function(CashMineResponse) _then;

/// Create a copy of CashMineResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? items = null,Object? totalBalance = null,}) {
  return _then(_self.copyWith(
items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<CashBoxResponse>,totalBalance: null == totalBalance ? _self.totalBalance : totalBalance // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _CashMineResponse implements CashMineResponse {
  const _CashMineResponse({required final  List<CashBoxResponse> items, required this.totalBalance}): _items = items;
  factory _CashMineResponse.fromJson(Map<String, dynamic> json) => _$CashMineResponseFromJson(json);

 final  List<CashBoxResponse> _items;
@override List<CashBoxResponse> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

@override final  double totalBalance;

/// Create a copy of CashMineResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CashMineResponseCopyWith<_CashMineResponse> get copyWith => __$CashMineResponseCopyWithImpl<_CashMineResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CashMineResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CashMineResponse&&const DeepCollectionEquality().equals(other._items, _items)&&(identical(other.totalBalance, totalBalance) || other.totalBalance == totalBalance));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_items),totalBalance);

@override
String toString() {
  return 'CashMineResponse(items: $items, totalBalance: $totalBalance)';
}


}

/// @nodoc
abstract mixin class _$CashMineResponseCopyWith<$Res> implements $CashMineResponseCopyWith<$Res> {
  factory _$CashMineResponseCopyWith(_CashMineResponse value, $Res Function(_CashMineResponse) _then) = __$CashMineResponseCopyWithImpl;
@override @useResult
$Res call({
 List<CashBoxResponse> items, double totalBalance
});



}
/// @nodoc
class __$CashMineResponseCopyWithImpl<$Res>
    implements _$CashMineResponseCopyWith<$Res> {
  __$CashMineResponseCopyWithImpl(this._self, this._then);

  final _CashMineResponse _self;
  final $Res Function(_CashMineResponse) _then;

/// Create a copy of CashMineResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? items = null,Object? totalBalance = null,}) {
  return _then(_CashMineResponse(
items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<CashBoxResponse>,totalBalance: null == totalBalance ? _self.totalBalance : totalBalance // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

// dart format on
