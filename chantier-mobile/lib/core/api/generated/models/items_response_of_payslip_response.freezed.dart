// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'items_response_of_payslip_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ItemsResponseOfPayslipResponse {

 List<PayslipResponse> get items;
/// Create a copy of ItemsResponseOfPayslipResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ItemsResponseOfPayslipResponseCopyWith<ItemsResponseOfPayslipResponse> get copyWith => _$ItemsResponseOfPayslipResponseCopyWithImpl<ItemsResponseOfPayslipResponse>(this as ItemsResponseOfPayslipResponse, _$identity);

  /// Serializes this ItemsResponseOfPayslipResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ItemsResponseOfPayslipResponse&&const DeepCollectionEquality().equals(other.items, items));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(items));

@override
String toString() {
  return 'ItemsResponseOfPayslipResponse(items: $items)';
}


}

/// @nodoc
abstract mixin class $ItemsResponseOfPayslipResponseCopyWith<$Res>  {
  factory $ItemsResponseOfPayslipResponseCopyWith(ItemsResponseOfPayslipResponse value, $Res Function(ItemsResponseOfPayslipResponse) _then) = _$ItemsResponseOfPayslipResponseCopyWithImpl;
@useResult
$Res call({
 List<PayslipResponse> items
});



}
/// @nodoc
class _$ItemsResponseOfPayslipResponseCopyWithImpl<$Res>
    implements $ItemsResponseOfPayslipResponseCopyWith<$Res> {
  _$ItemsResponseOfPayslipResponseCopyWithImpl(this._self, this._then);

  final ItemsResponseOfPayslipResponse _self;
  final $Res Function(ItemsResponseOfPayslipResponse) _then;

/// Create a copy of ItemsResponseOfPayslipResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? items = null,}) {
  return _then(_self.copyWith(
items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<PayslipResponse>,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _ItemsResponseOfPayslipResponse implements ItemsResponseOfPayslipResponse {
  const _ItemsResponseOfPayslipResponse({required final  List<PayslipResponse> items}): _items = items;
  factory _ItemsResponseOfPayslipResponse.fromJson(Map<String, dynamic> json) => _$ItemsResponseOfPayslipResponseFromJson(json);

 final  List<PayslipResponse> _items;
@override List<PayslipResponse> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}


/// Create a copy of ItemsResponseOfPayslipResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ItemsResponseOfPayslipResponseCopyWith<_ItemsResponseOfPayslipResponse> get copyWith => __$ItemsResponseOfPayslipResponseCopyWithImpl<_ItemsResponseOfPayslipResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ItemsResponseOfPayslipResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ItemsResponseOfPayslipResponse&&const DeepCollectionEquality().equals(other._items, _items));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_items));

@override
String toString() {
  return 'ItemsResponseOfPayslipResponse(items: $items)';
}


}

/// @nodoc
abstract mixin class _$ItemsResponseOfPayslipResponseCopyWith<$Res> implements $ItemsResponseOfPayslipResponseCopyWith<$Res> {
  factory _$ItemsResponseOfPayslipResponseCopyWith(_ItemsResponseOfPayslipResponse value, $Res Function(_ItemsResponseOfPayslipResponse) _then) = __$ItemsResponseOfPayslipResponseCopyWithImpl;
@override @useResult
$Res call({
 List<PayslipResponse> items
});



}
/// @nodoc
class __$ItemsResponseOfPayslipResponseCopyWithImpl<$Res>
    implements _$ItemsResponseOfPayslipResponseCopyWith<$Res> {
  __$ItemsResponseOfPayslipResponseCopyWithImpl(this._self, this._then);

  final _ItemsResponseOfPayslipResponse _self;
  final $Res Function(_ItemsResponseOfPayslipResponse) _then;

/// Create a copy of ItemsResponseOfPayslipResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? items = null,}) {
  return _then(_ItemsResponseOfPayslipResponse(
items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<PayslipResponse>,
  ));
}


}

// dart format on
