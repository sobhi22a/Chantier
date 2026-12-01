// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'purchase_order_line_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PurchaseOrderLineResponse {

 String get requestId; String get requestNumber;
/// Create a copy of PurchaseOrderLineResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PurchaseOrderLineResponseCopyWith<PurchaseOrderLineResponse> get copyWith => _$PurchaseOrderLineResponseCopyWithImpl<PurchaseOrderLineResponse>(this as PurchaseOrderLineResponse, _$identity);

  /// Serializes this PurchaseOrderLineResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PurchaseOrderLineResponse&&(identical(other.requestId, requestId) || other.requestId == requestId)&&(identical(other.requestNumber, requestNumber) || other.requestNumber == requestNumber));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,requestId,requestNumber);

@override
String toString() {
  return 'PurchaseOrderLineResponse(requestId: $requestId, requestNumber: $requestNumber)';
}


}

/// @nodoc
abstract mixin class $PurchaseOrderLineResponseCopyWith<$Res>  {
  factory $PurchaseOrderLineResponseCopyWith(PurchaseOrderLineResponse value, $Res Function(PurchaseOrderLineResponse) _then) = _$PurchaseOrderLineResponseCopyWithImpl;
@useResult
$Res call({
 String requestId, String requestNumber
});



}
/// @nodoc
class _$PurchaseOrderLineResponseCopyWithImpl<$Res>
    implements $PurchaseOrderLineResponseCopyWith<$Res> {
  _$PurchaseOrderLineResponseCopyWithImpl(this._self, this._then);

  final PurchaseOrderLineResponse _self;
  final $Res Function(PurchaseOrderLineResponse) _then;

/// Create a copy of PurchaseOrderLineResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? requestId = null,Object? requestNumber = null,}) {
  return _then(_self.copyWith(
requestId: null == requestId ? _self.requestId : requestId // ignore: cast_nullable_to_non_nullable
as String,requestNumber: null == requestNumber ? _self.requestNumber : requestNumber // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _PurchaseOrderLineResponse implements PurchaseOrderLineResponse {
  const _PurchaseOrderLineResponse({required this.requestId, required this.requestNumber});
  factory _PurchaseOrderLineResponse.fromJson(Map<String, dynamic> json) => _$PurchaseOrderLineResponseFromJson(json);

@override final  String requestId;
@override final  String requestNumber;

/// Create a copy of PurchaseOrderLineResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PurchaseOrderLineResponseCopyWith<_PurchaseOrderLineResponse> get copyWith => __$PurchaseOrderLineResponseCopyWithImpl<_PurchaseOrderLineResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PurchaseOrderLineResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PurchaseOrderLineResponse&&(identical(other.requestId, requestId) || other.requestId == requestId)&&(identical(other.requestNumber, requestNumber) || other.requestNumber == requestNumber));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,requestId,requestNumber);

@override
String toString() {
  return 'PurchaseOrderLineResponse(requestId: $requestId, requestNumber: $requestNumber)';
}


}

/// @nodoc
abstract mixin class _$PurchaseOrderLineResponseCopyWith<$Res> implements $PurchaseOrderLineResponseCopyWith<$Res> {
  factory _$PurchaseOrderLineResponseCopyWith(_PurchaseOrderLineResponse value, $Res Function(_PurchaseOrderLineResponse) _then) = __$PurchaseOrderLineResponseCopyWithImpl;
@override @useResult
$Res call({
 String requestId, String requestNumber
});



}
/// @nodoc
class __$PurchaseOrderLineResponseCopyWithImpl<$Res>
    implements _$PurchaseOrderLineResponseCopyWith<$Res> {
  __$PurchaseOrderLineResponseCopyWithImpl(this._self, this._then);

  final _PurchaseOrderLineResponse _self;
  final $Res Function(_PurchaseOrderLineResponse) _then;

/// Create a copy of PurchaseOrderLineResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? requestId = null,Object? requestNumber = null,}) {
  return _then(_PurchaseOrderLineResponse(
requestId: null == requestId ? _self.requestId : requestId // ignore: cast_nullable_to_non_nullable
as String,requestNumber: null == requestNumber ? _self.requestNumber : requestNumber // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
