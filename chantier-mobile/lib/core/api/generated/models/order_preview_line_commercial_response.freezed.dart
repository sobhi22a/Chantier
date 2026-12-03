// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'order_preview_line_commercial_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$OrderPreviewLineCommercialResponse {

/// Prix appliqué : celui saisi, sinon celui de la fiche.
 double get unitPrice; MeasureUnit get priceUnit; double get amount;/// Prix de la fiche produit, dans la même unité.
 double get productUnitPrice;
/// Create a copy of OrderPreviewLineCommercialResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OrderPreviewLineCommercialResponseCopyWith<OrderPreviewLineCommercialResponse> get copyWith => _$OrderPreviewLineCommercialResponseCopyWithImpl<OrderPreviewLineCommercialResponse>(this as OrderPreviewLineCommercialResponse, _$identity);

  /// Serializes this OrderPreviewLineCommercialResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OrderPreviewLineCommercialResponse&&(identical(other.unitPrice, unitPrice) || other.unitPrice == unitPrice)&&(identical(other.priceUnit, priceUnit) || other.priceUnit == priceUnit)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.productUnitPrice, productUnitPrice) || other.productUnitPrice == productUnitPrice));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,unitPrice,priceUnit,amount,productUnitPrice);

@override
String toString() {
  return 'OrderPreviewLineCommercialResponse(unitPrice: $unitPrice, priceUnit: $priceUnit, amount: $amount, productUnitPrice: $productUnitPrice)';
}


}

/// @nodoc
abstract mixin class $OrderPreviewLineCommercialResponseCopyWith<$Res>  {
  factory $OrderPreviewLineCommercialResponseCopyWith(OrderPreviewLineCommercialResponse value, $Res Function(OrderPreviewLineCommercialResponse) _then) = _$OrderPreviewLineCommercialResponseCopyWithImpl;
@useResult
$Res call({
 double unitPrice, MeasureUnit priceUnit, double amount, double productUnitPrice
});



}
/// @nodoc
class _$OrderPreviewLineCommercialResponseCopyWithImpl<$Res>
    implements $OrderPreviewLineCommercialResponseCopyWith<$Res> {
  _$OrderPreviewLineCommercialResponseCopyWithImpl(this._self, this._then);

  final OrderPreviewLineCommercialResponse _self;
  final $Res Function(OrderPreviewLineCommercialResponse) _then;

/// Create a copy of OrderPreviewLineCommercialResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? unitPrice = null,Object? priceUnit = null,Object? amount = null,Object? productUnitPrice = null,}) {
  return _then(_self.copyWith(
unitPrice: null == unitPrice ? _self.unitPrice : unitPrice // ignore: cast_nullable_to_non_nullable
as double,priceUnit: null == priceUnit ? _self.priceUnit : priceUnit // ignore: cast_nullable_to_non_nullable
as MeasureUnit,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as double,productUnitPrice: null == productUnitPrice ? _self.productUnitPrice : productUnitPrice // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _OrderPreviewLineCommercialResponse implements OrderPreviewLineCommercialResponse {
  const _OrderPreviewLineCommercialResponse({required this.unitPrice, required this.priceUnit, required this.amount, required this.productUnitPrice});
  factory _OrderPreviewLineCommercialResponse.fromJson(Map<String, dynamic> json) => _$OrderPreviewLineCommercialResponseFromJson(json);

/// Prix appliqué : celui saisi, sinon celui de la fiche.
@override final  double unitPrice;
@override final  MeasureUnit priceUnit;
@override final  double amount;
/// Prix de la fiche produit, dans la même unité.
@override final  double productUnitPrice;

/// Create a copy of OrderPreviewLineCommercialResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OrderPreviewLineCommercialResponseCopyWith<_OrderPreviewLineCommercialResponse> get copyWith => __$OrderPreviewLineCommercialResponseCopyWithImpl<_OrderPreviewLineCommercialResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$OrderPreviewLineCommercialResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _OrderPreviewLineCommercialResponse&&(identical(other.unitPrice, unitPrice) || other.unitPrice == unitPrice)&&(identical(other.priceUnit, priceUnit) || other.priceUnit == priceUnit)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.productUnitPrice, productUnitPrice) || other.productUnitPrice == productUnitPrice));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,unitPrice,priceUnit,amount,productUnitPrice);

@override
String toString() {
  return 'OrderPreviewLineCommercialResponse(unitPrice: $unitPrice, priceUnit: $priceUnit, amount: $amount, productUnitPrice: $productUnitPrice)';
}


}

/// @nodoc
abstract mixin class _$OrderPreviewLineCommercialResponseCopyWith<$Res> implements $OrderPreviewLineCommercialResponseCopyWith<$Res> {
  factory _$OrderPreviewLineCommercialResponseCopyWith(_OrderPreviewLineCommercialResponse value, $Res Function(_OrderPreviewLineCommercialResponse) _then) = __$OrderPreviewLineCommercialResponseCopyWithImpl;
@override @useResult
$Res call({
 double unitPrice, MeasureUnit priceUnit, double amount, double productUnitPrice
});



}
/// @nodoc
class __$OrderPreviewLineCommercialResponseCopyWithImpl<$Res>
    implements _$OrderPreviewLineCommercialResponseCopyWith<$Res> {
  __$OrderPreviewLineCommercialResponseCopyWithImpl(this._self, this._then);

  final _OrderPreviewLineCommercialResponse _self;
  final $Res Function(_OrderPreviewLineCommercialResponse) _then;

/// Create a copy of OrderPreviewLineCommercialResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? unitPrice = null,Object? priceUnit = null,Object? amount = null,Object? productUnitPrice = null,}) {
  return _then(_OrderPreviewLineCommercialResponse(
unitPrice: null == unitPrice ? _self.unitPrice : unitPrice // ignore: cast_nullable_to_non_nullable
as double,priceUnit: null == priceUnit ? _self.priceUnit : priceUnit // ignore: cast_nullable_to_non_nullable
as MeasureUnit,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as double,productUnitPrice: null == productUnitPrice ? _self.productUnitPrice : productUnitPrice // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

// dart format on
