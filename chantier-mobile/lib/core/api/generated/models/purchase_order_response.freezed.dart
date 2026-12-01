// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'purchase_order_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PurchaseOrderResponse {

 String get id; String get number; String get supplierId; String? get supplierName; DateTime get orderDate; List<PurchaseOrderLineResponse> get lines;
/// Create a copy of PurchaseOrderResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PurchaseOrderResponseCopyWith<PurchaseOrderResponse> get copyWith => _$PurchaseOrderResponseCopyWithImpl<PurchaseOrderResponse>(this as PurchaseOrderResponse, _$identity);

  /// Serializes this PurchaseOrderResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PurchaseOrderResponse&&(identical(other.id, id) || other.id == id)&&(identical(other.number, number) || other.number == number)&&(identical(other.supplierId, supplierId) || other.supplierId == supplierId)&&(identical(other.supplierName, supplierName) || other.supplierName == supplierName)&&(identical(other.orderDate, orderDate) || other.orderDate == orderDate)&&const DeepCollectionEquality().equals(other.lines, lines));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,number,supplierId,supplierName,orderDate,const DeepCollectionEquality().hash(lines));

@override
String toString() {
  return 'PurchaseOrderResponse(id: $id, number: $number, supplierId: $supplierId, supplierName: $supplierName, orderDate: $orderDate, lines: $lines)';
}


}

/// @nodoc
abstract mixin class $PurchaseOrderResponseCopyWith<$Res>  {
  factory $PurchaseOrderResponseCopyWith(PurchaseOrderResponse value, $Res Function(PurchaseOrderResponse) _then) = _$PurchaseOrderResponseCopyWithImpl;
@useResult
$Res call({
 String id, String number, String supplierId, String? supplierName, DateTime orderDate, List<PurchaseOrderLineResponse> lines
});



}
/// @nodoc
class _$PurchaseOrderResponseCopyWithImpl<$Res>
    implements $PurchaseOrderResponseCopyWith<$Res> {
  _$PurchaseOrderResponseCopyWithImpl(this._self, this._then);

  final PurchaseOrderResponse _self;
  final $Res Function(PurchaseOrderResponse) _then;

/// Create a copy of PurchaseOrderResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? number = null,Object? supplierId = null,Object? supplierName = freezed,Object? orderDate = null,Object? lines = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as String,supplierId: null == supplierId ? _self.supplierId : supplierId // ignore: cast_nullable_to_non_nullable
as String,supplierName: freezed == supplierName ? _self.supplierName : supplierName // ignore: cast_nullable_to_non_nullable
as String?,orderDate: null == orderDate ? _self.orderDate : orderDate // ignore: cast_nullable_to_non_nullable
as DateTime,lines: null == lines ? _self.lines : lines // ignore: cast_nullable_to_non_nullable
as List<PurchaseOrderLineResponse>,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _PurchaseOrderResponse implements PurchaseOrderResponse {
  const _PurchaseOrderResponse({required this.id, required this.number, required this.supplierId, required this.supplierName, required this.orderDate, required final  List<PurchaseOrderLineResponse> lines}): _lines = lines;
  factory _PurchaseOrderResponse.fromJson(Map<String, dynamic> json) => _$PurchaseOrderResponseFromJson(json);

@override final  String id;
@override final  String number;
@override final  String supplierId;
@override final  String? supplierName;
@override final  DateTime orderDate;
 final  List<PurchaseOrderLineResponse> _lines;
@override List<PurchaseOrderLineResponse> get lines {
  if (_lines is EqualUnmodifiableListView) return _lines;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_lines);
}


/// Create a copy of PurchaseOrderResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PurchaseOrderResponseCopyWith<_PurchaseOrderResponse> get copyWith => __$PurchaseOrderResponseCopyWithImpl<_PurchaseOrderResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PurchaseOrderResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PurchaseOrderResponse&&(identical(other.id, id) || other.id == id)&&(identical(other.number, number) || other.number == number)&&(identical(other.supplierId, supplierId) || other.supplierId == supplierId)&&(identical(other.supplierName, supplierName) || other.supplierName == supplierName)&&(identical(other.orderDate, orderDate) || other.orderDate == orderDate)&&const DeepCollectionEquality().equals(other._lines, _lines));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,number,supplierId,supplierName,orderDate,const DeepCollectionEquality().hash(_lines));

@override
String toString() {
  return 'PurchaseOrderResponse(id: $id, number: $number, supplierId: $supplierId, supplierName: $supplierName, orderDate: $orderDate, lines: $lines)';
}


}

/// @nodoc
abstract mixin class _$PurchaseOrderResponseCopyWith<$Res> implements $PurchaseOrderResponseCopyWith<$Res> {
  factory _$PurchaseOrderResponseCopyWith(_PurchaseOrderResponse value, $Res Function(_PurchaseOrderResponse) _then) = __$PurchaseOrderResponseCopyWithImpl;
@override @useResult
$Res call({
 String id, String number, String supplierId, String? supplierName, DateTime orderDate, List<PurchaseOrderLineResponse> lines
});



}
/// @nodoc
class __$PurchaseOrderResponseCopyWithImpl<$Res>
    implements _$PurchaseOrderResponseCopyWith<$Res> {
  __$PurchaseOrderResponseCopyWithImpl(this._self, this._then);

  final _PurchaseOrderResponse _self;
  final $Res Function(_PurchaseOrderResponse) _then;

/// Create a copy of PurchaseOrderResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? number = null,Object? supplierId = null,Object? supplierName = freezed,Object? orderDate = null,Object? lines = null,}) {
  return _then(_PurchaseOrderResponse(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as String,supplierId: null == supplierId ? _self.supplierId : supplierId // ignore: cast_nullable_to_non_nullable
as String,supplierName: freezed == supplierName ? _self.supplierName : supplierName // ignore: cast_nullable_to_non_nullable
as String?,orderDate: null == orderDate ? _self.orderDate : orderDate // ignore: cast_nullable_to_non_nullable
as DateTime,lines: null == lines ? _self._lines : lines // ignore: cast_nullable_to_non_nullable
as List<PurchaseOrderLineResponse>,
  ));
}


}

// dart format on
