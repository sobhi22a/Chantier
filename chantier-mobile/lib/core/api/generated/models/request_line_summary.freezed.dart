// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'request_line_summary.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$RequestLineSummary {

 String get id; int get lineNumber; String get number; ProductRefResponse get product; Quantity get quantity; RequestStatus get status;
/// Create a copy of RequestLineSummary
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RequestLineSummaryCopyWith<RequestLineSummary> get copyWith => _$RequestLineSummaryCopyWithImpl<RequestLineSummary>(this as RequestLineSummary, _$identity);

  /// Serializes this RequestLineSummary to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RequestLineSummary&&(identical(other.id, id) || other.id == id)&&(identical(other.lineNumber, lineNumber) || other.lineNumber == lineNumber)&&(identical(other.number, number) || other.number == number)&&(identical(other.product, product) || other.product == product)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.status, status) || other.status == status));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,lineNumber,number,product,quantity,status);

@override
String toString() {
  return 'RequestLineSummary(id: $id, lineNumber: $lineNumber, number: $number, product: $product, quantity: $quantity, status: $status)';
}


}

/// @nodoc
abstract mixin class $RequestLineSummaryCopyWith<$Res>  {
  factory $RequestLineSummaryCopyWith(RequestLineSummary value, $Res Function(RequestLineSummary) _then) = _$RequestLineSummaryCopyWithImpl;
@useResult
$Res call({
 String id, int lineNumber, String number, ProductRefResponse product, Quantity quantity, RequestStatus status
});



}
/// @nodoc
class _$RequestLineSummaryCopyWithImpl<$Res>
    implements $RequestLineSummaryCopyWith<$Res> {
  _$RequestLineSummaryCopyWithImpl(this._self, this._then);

  final RequestLineSummary _self;
  final $Res Function(RequestLineSummary) _then;

/// Create a copy of RequestLineSummary
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? lineNumber = null,Object? number = null,Object? product = null,Object? quantity = null,Object? status = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,lineNumber: null == lineNumber ? _self.lineNumber : lineNumber // ignore: cast_nullable_to_non_nullable
as int,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as String,product: null == product ? _self.product : product // ignore: cast_nullable_to_non_nullable
as ProductRefResponse,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as Quantity,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as RequestStatus,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _RequestLineSummary implements RequestLineSummary {
  const _RequestLineSummary({required this.id, required this.lineNumber, required this.number, required this.product, required this.quantity, required this.status});
  factory _RequestLineSummary.fromJson(Map<String, dynamic> json) => _$RequestLineSummaryFromJson(json);

@override final  String id;
@override final  int lineNumber;
@override final  String number;
@override final  ProductRefResponse product;
@override final  Quantity quantity;
@override final  RequestStatus status;

/// Create a copy of RequestLineSummary
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RequestLineSummaryCopyWith<_RequestLineSummary> get copyWith => __$RequestLineSummaryCopyWithImpl<_RequestLineSummary>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RequestLineSummaryToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _RequestLineSummary&&(identical(other.id, id) || other.id == id)&&(identical(other.lineNumber, lineNumber) || other.lineNumber == lineNumber)&&(identical(other.number, number) || other.number == number)&&(identical(other.product, product) || other.product == product)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.status, status) || other.status == status));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,lineNumber,number,product,quantity,status);

@override
String toString() {
  return 'RequestLineSummary(id: $id, lineNumber: $lineNumber, number: $number, product: $product, quantity: $quantity, status: $status)';
}


}

/// @nodoc
abstract mixin class _$RequestLineSummaryCopyWith<$Res> implements $RequestLineSummaryCopyWith<$Res> {
  factory _$RequestLineSummaryCopyWith(_RequestLineSummary value, $Res Function(_RequestLineSummary) _then) = __$RequestLineSummaryCopyWithImpl;
@override @useResult
$Res call({
 String id, int lineNumber, String number, ProductRefResponse product, Quantity quantity, RequestStatus status
});



}
/// @nodoc
class __$RequestLineSummaryCopyWithImpl<$Res>
    implements _$RequestLineSummaryCopyWith<$Res> {
  __$RequestLineSummaryCopyWithImpl(this._self, this._then);

  final _RequestLineSummary _self;
  final $Res Function(_RequestLineSummary) _then;

/// Create a copy of RequestLineSummary
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? lineNumber = null,Object? number = null,Object? product = null,Object? quantity = null,Object? status = null,}) {
  return _then(_RequestLineSummary(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,lineNumber: null == lineNumber ? _self.lineNumber : lineNumber // ignore: cast_nullable_to_non_nullable
as int,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as String,product: null == product ? _self.product : product // ignore: cast_nullable_to_non_nullable
as ProductRefResponse,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as Quantity,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as RequestStatus,
  ));
}


}

// dart format on
