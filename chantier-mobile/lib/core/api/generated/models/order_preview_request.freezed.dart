// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'order_preview_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$OrderPreviewRequest {

/// 1 à 50 demandes distinctes.
 List<OrderPreviewLineRequest> get lines;
/// Create a copy of OrderPreviewRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OrderPreviewRequestCopyWith<OrderPreviewRequest> get copyWith => _$OrderPreviewRequestCopyWithImpl<OrderPreviewRequest>(this as OrderPreviewRequest, _$identity);

  /// Serializes this OrderPreviewRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OrderPreviewRequest&&const DeepCollectionEquality().equals(other.lines, lines));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(lines));

@override
String toString() {
  return 'OrderPreviewRequest(lines: $lines)';
}


}

/// @nodoc
abstract mixin class $OrderPreviewRequestCopyWith<$Res>  {
  factory $OrderPreviewRequestCopyWith(OrderPreviewRequest value, $Res Function(OrderPreviewRequest) _then) = _$OrderPreviewRequestCopyWithImpl;
@useResult
$Res call({
 List<OrderPreviewLineRequest> lines
});



}
/// @nodoc
class _$OrderPreviewRequestCopyWithImpl<$Res>
    implements $OrderPreviewRequestCopyWith<$Res> {
  _$OrderPreviewRequestCopyWithImpl(this._self, this._then);

  final OrderPreviewRequest _self;
  final $Res Function(OrderPreviewRequest) _then;

/// Create a copy of OrderPreviewRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? lines = null,}) {
  return _then(_self.copyWith(
lines: null == lines ? _self.lines : lines // ignore: cast_nullable_to_non_nullable
as List<OrderPreviewLineRequest>,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _OrderPreviewRequest implements OrderPreviewRequest {
  const _OrderPreviewRequest({required final  List<OrderPreviewLineRequest> lines}): _lines = lines;
  factory _OrderPreviewRequest.fromJson(Map<String, dynamic> json) => _$OrderPreviewRequestFromJson(json);

/// 1 à 50 demandes distinctes.
 final  List<OrderPreviewLineRequest> _lines;
/// 1 à 50 demandes distinctes.
@override List<OrderPreviewLineRequest> get lines {
  if (_lines is EqualUnmodifiableListView) return _lines;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_lines);
}


/// Create a copy of OrderPreviewRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OrderPreviewRequestCopyWith<_OrderPreviewRequest> get copyWith => __$OrderPreviewRequestCopyWithImpl<_OrderPreviewRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$OrderPreviewRequestToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _OrderPreviewRequest&&const DeepCollectionEquality().equals(other._lines, _lines));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_lines));

@override
String toString() {
  return 'OrderPreviewRequest(lines: $lines)';
}


}

/// @nodoc
abstract mixin class _$OrderPreviewRequestCopyWith<$Res> implements $OrderPreviewRequestCopyWith<$Res> {
  factory _$OrderPreviewRequestCopyWith(_OrderPreviewRequest value, $Res Function(_OrderPreviewRequest) _then) = __$OrderPreviewRequestCopyWithImpl;
@override @useResult
$Res call({
 List<OrderPreviewLineRequest> lines
});



}
/// @nodoc
class __$OrderPreviewRequestCopyWithImpl<$Res>
    implements _$OrderPreviewRequestCopyWith<$Res> {
  __$OrderPreviewRequestCopyWithImpl(this._self, this._then);

  final _OrderPreviewRequest _self;
  final $Res Function(_OrderPreviewRequest) _then;

/// Create a copy of OrderPreviewRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? lines = null,}) {
  return _then(_OrderPreviewRequest(
lines: null == lines ? _self._lines : lines // ignore: cast_nullable_to_non_nullable
as List<OrderPreviewLineRequest>,
  ));
}


}

// dart format on
