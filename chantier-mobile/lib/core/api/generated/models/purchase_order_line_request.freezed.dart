// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'purchase_order_line_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PurchaseOrderLineRequest {

 String get requestId;/// Montant affiché à l'aperçu. S'il ne correspond plus au montant calculé, la ligne est refusée (`PRIX_MODIFIE`).
 double? get expectedAmount;/// Prix propre à cette commande, par unité du prix de la fiche ; absent : celui de la fiche. Demande `Prices.View`.
 double? get unitPrice;
/// Create a copy of PurchaseOrderLineRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PurchaseOrderLineRequestCopyWith<PurchaseOrderLineRequest> get copyWith => _$PurchaseOrderLineRequestCopyWithImpl<PurchaseOrderLineRequest>(this as PurchaseOrderLineRequest, _$identity);

  /// Serializes this PurchaseOrderLineRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PurchaseOrderLineRequest&&(identical(other.requestId, requestId) || other.requestId == requestId)&&(identical(other.expectedAmount, expectedAmount) || other.expectedAmount == expectedAmount)&&(identical(other.unitPrice, unitPrice) || other.unitPrice == unitPrice));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,requestId,expectedAmount,unitPrice);

@override
String toString() {
  return 'PurchaseOrderLineRequest(requestId: $requestId, expectedAmount: $expectedAmount, unitPrice: $unitPrice)';
}


}

/// @nodoc
abstract mixin class $PurchaseOrderLineRequestCopyWith<$Res>  {
  factory $PurchaseOrderLineRequestCopyWith(PurchaseOrderLineRequest value, $Res Function(PurchaseOrderLineRequest) _then) = _$PurchaseOrderLineRequestCopyWithImpl;
@useResult
$Res call({
 String requestId, double? expectedAmount, double? unitPrice
});



}
/// @nodoc
class _$PurchaseOrderLineRequestCopyWithImpl<$Res>
    implements $PurchaseOrderLineRequestCopyWith<$Res> {
  _$PurchaseOrderLineRequestCopyWithImpl(this._self, this._then);

  final PurchaseOrderLineRequest _self;
  final $Res Function(PurchaseOrderLineRequest) _then;

/// Create a copy of PurchaseOrderLineRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? requestId = null,Object? expectedAmount = freezed,Object? unitPrice = freezed,}) {
  return _then(_self.copyWith(
requestId: null == requestId ? _self.requestId : requestId // ignore: cast_nullable_to_non_nullable
as String,expectedAmount: freezed == expectedAmount ? _self.expectedAmount : expectedAmount // ignore: cast_nullable_to_non_nullable
as double?,unitPrice: freezed == unitPrice ? _self.unitPrice : unitPrice // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _PurchaseOrderLineRequest implements PurchaseOrderLineRequest {
  const _PurchaseOrderLineRequest({required this.requestId, this.expectedAmount, this.unitPrice});
  factory _PurchaseOrderLineRequest.fromJson(Map<String, dynamic> json) => _$PurchaseOrderLineRequestFromJson(json);

@override final  String requestId;
/// Montant affiché à l'aperçu. S'il ne correspond plus au montant calculé, la ligne est refusée (`PRIX_MODIFIE`).
@override final  double? expectedAmount;
/// Prix propre à cette commande, par unité du prix de la fiche ; absent : celui de la fiche. Demande `Prices.View`.
@override final  double? unitPrice;

/// Create a copy of PurchaseOrderLineRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PurchaseOrderLineRequestCopyWith<_PurchaseOrderLineRequest> get copyWith => __$PurchaseOrderLineRequestCopyWithImpl<_PurchaseOrderLineRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PurchaseOrderLineRequestToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PurchaseOrderLineRequest&&(identical(other.requestId, requestId) || other.requestId == requestId)&&(identical(other.expectedAmount, expectedAmount) || other.expectedAmount == expectedAmount)&&(identical(other.unitPrice, unitPrice) || other.unitPrice == unitPrice));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,requestId,expectedAmount,unitPrice);

@override
String toString() {
  return 'PurchaseOrderLineRequest(requestId: $requestId, expectedAmount: $expectedAmount, unitPrice: $unitPrice)';
}


}

/// @nodoc
abstract mixin class _$PurchaseOrderLineRequestCopyWith<$Res> implements $PurchaseOrderLineRequestCopyWith<$Res> {
  factory _$PurchaseOrderLineRequestCopyWith(_PurchaseOrderLineRequest value, $Res Function(_PurchaseOrderLineRequest) _then) = __$PurchaseOrderLineRequestCopyWithImpl;
@override @useResult
$Res call({
 String requestId, double? expectedAmount, double? unitPrice
});



}
/// @nodoc
class __$PurchaseOrderLineRequestCopyWithImpl<$Res>
    implements _$PurchaseOrderLineRequestCopyWith<$Res> {
  __$PurchaseOrderLineRequestCopyWithImpl(this._self, this._then);

  final _PurchaseOrderLineRequest _self;
  final $Res Function(_PurchaseOrderLineRequest) _then;

/// Create a copy of PurchaseOrderLineRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? requestId = null,Object? expectedAmount = freezed,Object? unitPrice = freezed,}) {
  return _then(_PurchaseOrderLineRequest(
requestId: null == requestId ? _self.requestId : requestId // ignore: cast_nullable_to_non_nullable
as String,expectedAmount: freezed == expectedAmount ? _self.expectedAmount : expectedAmount // ignore: cast_nullable_to_non_nullable
as double?,unitPrice: freezed == unitPrice ? _self.unitPrice : unitPrice // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}


}

// dart format on
