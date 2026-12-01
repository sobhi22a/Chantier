// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'last_supplier_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$LastSupplierResponse {

 String get productId; String get supplierId;
/// Create a copy of LastSupplierResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LastSupplierResponseCopyWith<LastSupplierResponse> get copyWith => _$LastSupplierResponseCopyWithImpl<LastSupplierResponse>(this as LastSupplierResponse, _$identity);

  /// Serializes this LastSupplierResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LastSupplierResponse&&(identical(other.productId, productId) || other.productId == productId)&&(identical(other.supplierId, supplierId) || other.supplierId == supplierId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,productId,supplierId);

@override
String toString() {
  return 'LastSupplierResponse(productId: $productId, supplierId: $supplierId)';
}


}

/// @nodoc
abstract mixin class $LastSupplierResponseCopyWith<$Res>  {
  factory $LastSupplierResponseCopyWith(LastSupplierResponse value, $Res Function(LastSupplierResponse) _then) = _$LastSupplierResponseCopyWithImpl;
@useResult
$Res call({
 String productId, String supplierId
});



}
/// @nodoc
class _$LastSupplierResponseCopyWithImpl<$Res>
    implements $LastSupplierResponseCopyWith<$Res> {
  _$LastSupplierResponseCopyWithImpl(this._self, this._then);

  final LastSupplierResponse _self;
  final $Res Function(LastSupplierResponse) _then;

/// Create a copy of LastSupplierResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? productId = null,Object? supplierId = null,}) {
  return _then(_self.copyWith(
productId: null == productId ? _self.productId : productId // ignore: cast_nullable_to_non_nullable
as String,supplierId: null == supplierId ? _self.supplierId : supplierId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _LastSupplierResponse implements LastSupplierResponse {
  const _LastSupplierResponse({required this.productId, required this.supplierId});
  factory _LastSupplierResponse.fromJson(Map<String, dynamic> json) => _$LastSupplierResponseFromJson(json);

@override final  String productId;
@override final  String supplierId;

/// Create a copy of LastSupplierResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LastSupplierResponseCopyWith<_LastSupplierResponse> get copyWith => __$LastSupplierResponseCopyWithImpl<_LastSupplierResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$LastSupplierResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _LastSupplierResponse&&(identical(other.productId, productId) || other.productId == productId)&&(identical(other.supplierId, supplierId) || other.supplierId == supplierId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,productId,supplierId);

@override
String toString() {
  return 'LastSupplierResponse(productId: $productId, supplierId: $supplierId)';
}


}

/// @nodoc
abstract mixin class _$LastSupplierResponseCopyWith<$Res> implements $LastSupplierResponseCopyWith<$Res> {
  factory _$LastSupplierResponseCopyWith(_LastSupplierResponse value, $Res Function(_LastSupplierResponse) _then) = __$LastSupplierResponseCopyWithImpl;
@override @useResult
$Res call({
 String productId, String supplierId
});



}
/// @nodoc
class __$LastSupplierResponseCopyWithImpl<$Res>
    implements _$LastSupplierResponseCopyWith<$Res> {
  __$LastSupplierResponseCopyWithImpl(this._self, this._then);

  final _LastSupplierResponse _self;
  final $Res Function(_LastSupplierResponse) _then;

/// Create a copy of LastSupplierResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? productId = null,Object? supplierId = null,}) {
  return _then(_LastSupplierResponse(
productId: null == productId ? _self.productId : productId // ignore: cast_nullable_to_non_nullable
as String,supplierId: null == supplierId ? _self.supplierId : supplierId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
