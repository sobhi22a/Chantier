// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'purchase_order_commercial_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PurchaseOrderCommercialResponse {

 double get total; int get unpricedLineCount;
/// Create a copy of PurchaseOrderCommercialResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PurchaseOrderCommercialResponseCopyWith<PurchaseOrderCommercialResponse> get copyWith => _$PurchaseOrderCommercialResponseCopyWithImpl<PurchaseOrderCommercialResponse>(this as PurchaseOrderCommercialResponse, _$identity);

  /// Serializes this PurchaseOrderCommercialResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PurchaseOrderCommercialResponse&&(identical(other.total, total) || other.total == total)&&(identical(other.unpricedLineCount, unpricedLineCount) || other.unpricedLineCount == unpricedLineCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,total,unpricedLineCount);

@override
String toString() {
  return 'PurchaseOrderCommercialResponse(total: $total, unpricedLineCount: $unpricedLineCount)';
}


}

/// @nodoc
abstract mixin class $PurchaseOrderCommercialResponseCopyWith<$Res>  {
  factory $PurchaseOrderCommercialResponseCopyWith(PurchaseOrderCommercialResponse value, $Res Function(PurchaseOrderCommercialResponse) _then) = _$PurchaseOrderCommercialResponseCopyWithImpl;
@useResult
$Res call({
 double total, int unpricedLineCount
});



}
/// @nodoc
class _$PurchaseOrderCommercialResponseCopyWithImpl<$Res>
    implements $PurchaseOrderCommercialResponseCopyWith<$Res> {
  _$PurchaseOrderCommercialResponseCopyWithImpl(this._self, this._then);

  final PurchaseOrderCommercialResponse _self;
  final $Res Function(PurchaseOrderCommercialResponse) _then;

/// Create a copy of PurchaseOrderCommercialResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? total = null,Object? unpricedLineCount = null,}) {
  return _then(_self.copyWith(
total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as double,unpricedLineCount: null == unpricedLineCount ? _self.unpricedLineCount : unpricedLineCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _PurchaseOrderCommercialResponse implements PurchaseOrderCommercialResponse {
  const _PurchaseOrderCommercialResponse({required this.total, required this.unpricedLineCount});
  factory _PurchaseOrderCommercialResponse.fromJson(Map<String, dynamic> json) => _$PurchaseOrderCommercialResponseFromJson(json);

@override final  double total;
@override final  int unpricedLineCount;

/// Create a copy of PurchaseOrderCommercialResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PurchaseOrderCommercialResponseCopyWith<_PurchaseOrderCommercialResponse> get copyWith => __$PurchaseOrderCommercialResponseCopyWithImpl<_PurchaseOrderCommercialResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PurchaseOrderCommercialResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PurchaseOrderCommercialResponse&&(identical(other.total, total) || other.total == total)&&(identical(other.unpricedLineCount, unpricedLineCount) || other.unpricedLineCount == unpricedLineCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,total,unpricedLineCount);

@override
String toString() {
  return 'PurchaseOrderCommercialResponse(total: $total, unpricedLineCount: $unpricedLineCount)';
}


}

/// @nodoc
abstract mixin class _$PurchaseOrderCommercialResponseCopyWith<$Res> implements $PurchaseOrderCommercialResponseCopyWith<$Res> {
  factory _$PurchaseOrderCommercialResponseCopyWith(_PurchaseOrderCommercialResponse value, $Res Function(_PurchaseOrderCommercialResponse) _then) = __$PurchaseOrderCommercialResponseCopyWithImpl;
@override @useResult
$Res call({
 double total, int unpricedLineCount
});



}
/// @nodoc
class __$PurchaseOrderCommercialResponseCopyWithImpl<$Res>
    implements _$PurchaseOrderCommercialResponseCopyWith<$Res> {
  __$PurchaseOrderCommercialResponseCopyWithImpl(this._self, this._then);

  final _PurchaseOrderCommercialResponse _self;
  final $Res Function(_PurchaseOrderCommercialResponse) _then;

/// Create a copy of PurchaseOrderCommercialResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? total = null,Object? unpricedLineCount = null,}) {
  return _then(_PurchaseOrderCommercialResponse(
total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as double,unpricedLineCount: null == unpricedLineCount ? _self.unpricedLineCount : unpricedLineCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
