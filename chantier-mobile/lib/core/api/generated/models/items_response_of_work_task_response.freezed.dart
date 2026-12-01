// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'items_response_of_work_task_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ItemsResponseOfWorkTaskResponse {

 List<WorkTaskResponse> get items;
/// Create a copy of ItemsResponseOfWorkTaskResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ItemsResponseOfWorkTaskResponseCopyWith<ItemsResponseOfWorkTaskResponse> get copyWith => _$ItemsResponseOfWorkTaskResponseCopyWithImpl<ItemsResponseOfWorkTaskResponse>(this as ItemsResponseOfWorkTaskResponse, _$identity);

  /// Serializes this ItemsResponseOfWorkTaskResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ItemsResponseOfWorkTaskResponse&&const DeepCollectionEquality().equals(other.items, items));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(items));

@override
String toString() {
  return 'ItemsResponseOfWorkTaskResponse(items: $items)';
}


}

/// @nodoc
abstract mixin class $ItemsResponseOfWorkTaskResponseCopyWith<$Res>  {
  factory $ItemsResponseOfWorkTaskResponseCopyWith(ItemsResponseOfWorkTaskResponse value, $Res Function(ItemsResponseOfWorkTaskResponse) _then) = _$ItemsResponseOfWorkTaskResponseCopyWithImpl;
@useResult
$Res call({
 List<WorkTaskResponse> items
});



}
/// @nodoc
class _$ItemsResponseOfWorkTaskResponseCopyWithImpl<$Res>
    implements $ItemsResponseOfWorkTaskResponseCopyWith<$Res> {
  _$ItemsResponseOfWorkTaskResponseCopyWithImpl(this._self, this._then);

  final ItemsResponseOfWorkTaskResponse _self;
  final $Res Function(ItemsResponseOfWorkTaskResponse) _then;

/// Create a copy of ItemsResponseOfWorkTaskResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? items = null,}) {
  return _then(_self.copyWith(
items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<WorkTaskResponse>,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _ItemsResponseOfWorkTaskResponse implements ItemsResponseOfWorkTaskResponse {
  const _ItemsResponseOfWorkTaskResponse({required final  List<WorkTaskResponse> items}): _items = items;
  factory _ItemsResponseOfWorkTaskResponse.fromJson(Map<String, dynamic> json) => _$ItemsResponseOfWorkTaskResponseFromJson(json);

 final  List<WorkTaskResponse> _items;
@override List<WorkTaskResponse> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}


/// Create a copy of ItemsResponseOfWorkTaskResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ItemsResponseOfWorkTaskResponseCopyWith<_ItemsResponseOfWorkTaskResponse> get copyWith => __$ItemsResponseOfWorkTaskResponseCopyWithImpl<_ItemsResponseOfWorkTaskResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ItemsResponseOfWorkTaskResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ItemsResponseOfWorkTaskResponse&&const DeepCollectionEquality().equals(other._items, _items));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_items));

@override
String toString() {
  return 'ItemsResponseOfWorkTaskResponse(items: $items)';
}


}

/// @nodoc
abstract mixin class _$ItemsResponseOfWorkTaskResponseCopyWith<$Res> implements $ItemsResponseOfWorkTaskResponseCopyWith<$Res> {
  factory _$ItemsResponseOfWorkTaskResponseCopyWith(_ItemsResponseOfWorkTaskResponse value, $Res Function(_ItemsResponseOfWorkTaskResponse) _then) = __$ItemsResponseOfWorkTaskResponseCopyWithImpl;
@override @useResult
$Res call({
 List<WorkTaskResponse> items
});



}
/// @nodoc
class __$ItemsResponseOfWorkTaskResponseCopyWithImpl<$Res>
    implements _$ItemsResponseOfWorkTaskResponseCopyWith<$Res> {
  __$ItemsResponseOfWorkTaskResponseCopyWithImpl(this._self, this._then);

  final _ItemsResponseOfWorkTaskResponse _self;
  final $Res Function(_ItemsResponseOfWorkTaskResponse) _then;

/// Create a copy of ItemsResponseOfWorkTaskResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? items = null,}) {
  return _then(_ItemsResponseOfWorkTaskResponse(
items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<WorkTaskResponse>,
  ));
}


}

// dart format on
