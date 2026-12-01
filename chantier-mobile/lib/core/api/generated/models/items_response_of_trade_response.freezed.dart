// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'items_response_of_trade_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ItemsResponseOfTradeResponse {

 List<TradeResponse> get items;
/// Create a copy of ItemsResponseOfTradeResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ItemsResponseOfTradeResponseCopyWith<ItemsResponseOfTradeResponse> get copyWith => _$ItemsResponseOfTradeResponseCopyWithImpl<ItemsResponseOfTradeResponse>(this as ItemsResponseOfTradeResponse, _$identity);

  /// Serializes this ItemsResponseOfTradeResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ItemsResponseOfTradeResponse&&const DeepCollectionEquality().equals(other.items, items));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(items));

@override
String toString() {
  return 'ItemsResponseOfTradeResponse(items: $items)';
}


}

/// @nodoc
abstract mixin class $ItemsResponseOfTradeResponseCopyWith<$Res>  {
  factory $ItemsResponseOfTradeResponseCopyWith(ItemsResponseOfTradeResponse value, $Res Function(ItemsResponseOfTradeResponse) _then) = _$ItemsResponseOfTradeResponseCopyWithImpl;
@useResult
$Res call({
 List<TradeResponse> items
});



}
/// @nodoc
class _$ItemsResponseOfTradeResponseCopyWithImpl<$Res>
    implements $ItemsResponseOfTradeResponseCopyWith<$Res> {
  _$ItemsResponseOfTradeResponseCopyWithImpl(this._self, this._then);

  final ItemsResponseOfTradeResponse _self;
  final $Res Function(ItemsResponseOfTradeResponse) _then;

/// Create a copy of ItemsResponseOfTradeResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? items = null,}) {
  return _then(_self.copyWith(
items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<TradeResponse>,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _ItemsResponseOfTradeResponse implements ItemsResponseOfTradeResponse {
  const _ItemsResponseOfTradeResponse({required final  List<TradeResponse> items}): _items = items;
  factory _ItemsResponseOfTradeResponse.fromJson(Map<String, dynamic> json) => _$ItemsResponseOfTradeResponseFromJson(json);

 final  List<TradeResponse> _items;
@override List<TradeResponse> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}


/// Create a copy of ItemsResponseOfTradeResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ItemsResponseOfTradeResponseCopyWith<_ItemsResponseOfTradeResponse> get copyWith => __$ItemsResponseOfTradeResponseCopyWithImpl<_ItemsResponseOfTradeResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ItemsResponseOfTradeResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ItemsResponseOfTradeResponse&&const DeepCollectionEquality().equals(other._items, _items));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_items));

@override
String toString() {
  return 'ItemsResponseOfTradeResponse(items: $items)';
}


}

/// @nodoc
abstract mixin class _$ItemsResponseOfTradeResponseCopyWith<$Res> implements $ItemsResponseOfTradeResponseCopyWith<$Res> {
  factory _$ItemsResponseOfTradeResponseCopyWith(_ItemsResponseOfTradeResponse value, $Res Function(_ItemsResponseOfTradeResponse) _then) = __$ItemsResponseOfTradeResponseCopyWithImpl;
@override @useResult
$Res call({
 List<TradeResponse> items
});



}
/// @nodoc
class __$ItemsResponseOfTradeResponseCopyWithImpl<$Res>
    implements _$ItemsResponseOfTradeResponseCopyWith<$Res> {
  __$ItemsResponseOfTradeResponseCopyWithImpl(this._self, this._then);

  final _ItemsResponseOfTradeResponse _self;
  final $Res Function(_ItemsResponseOfTradeResponse) _then;

/// Create a copy of ItemsResponseOfTradeResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? items = null,}) {
  return _then(_ItemsResponseOfTradeResponse(
items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<TradeResponse>,
  ));
}


}

// dart format on
