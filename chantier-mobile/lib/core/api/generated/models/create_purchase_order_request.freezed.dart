// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'create_purchase_order_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CreatePurchaseOrderRequest {

/// Identifiant généré par le client : un renvoi des mêmes demandes donne 200 et le même bon.
 String get clientId;/// Fournisseur du catalogue, actif (422 `FOURNISSEUR_INACTIF` sinon).
 String get supplierId;/// 1 à 50 demandes distinctes du chantier.
 List<PurchaseOrderLineRequest> get lines;/// Date de commande complète, pas dans le futur (heure d'Algérie).
 DateTime? get orderDate;/// Livraison prévue de toutes les demandes du bon, complète et pas avant la date de commande.
 DateTime? get expectedDeliveryDate;/// Référence externe (comptabilité, bon papier), 50 caractères au plus ; donnée commerciale.
 String? get purchaseOrderNumber;/// Remarque (200 caractères au plus), visible du chantier : aucun prix.
 String? get note;
/// Create a copy of CreatePurchaseOrderRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CreatePurchaseOrderRequestCopyWith<CreatePurchaseOrderRequest> get copyWith => _$CreatePurchaseOrderRequestCopyWithImpl<CreatePurchaseOrderRequest>(this as CreatePurchaseOrderRequest, _$identity);

  /// Serializes this CreatePurchaseOrderRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CreatePurchaseOrderRequest&&(identical(other.clientId, clientId) || other.clientId == clientId)&&(identical(other.supplierId, supplierId) || other.supplierId == supplierId)&&const DeepCollectionEquality().equals(other.lines, lines)&&(identical(other.orderDate, orderDate) || other.orderDate == orderDate)&&(identical(other.expectedDeliveryDate, expectedDeliveryDate) || other.expectedDeliveryDate == expectedDeliveryDate)&&(identical(other.purchaseOrderNumber, purchaseOrderNumber) || other.purchaseOrderNumber == purchaseOrderNumber)&&(identical(other.note, note) || other.note == note));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,clientId,supplierId,const DeepCollectionEquality().hash(lines),orderDate,expectedDeliveryDate,purchaseOrderNumber,note);

@override
String toString() {
  return 'CreatePurchaseOrderRequest(clientId: $clientId, supplierId: $supplierId, lines: $lines, orderDate: $orderDate, expectedDeliveryDate: $expectedDeliveryDate, purchaseOrderNumber: $purchaseOrderNumber, note: $note)';
}


}

/// @nodoc
abstract mixin class $CreatePurchaseOrderRequestCopyWith<$Res>  {
  factory $CreatePurchaseOrderRequestCopyWith(CreatePurchaseOrderRequest value, $Res Function(CreatePurchaseOrderRequest) _then) = _$CreatePurchaseOrderRequestCopyWithImpl;
@useResult
$Res call({
 String clientId, String supplierId, List<PurchaseOrderLineRequest> lines, DateTime? orderDate, DateTime? expectedDeliveryDate, String? purchaseOrderNumber, String? note
});



}
/// @nodoc
class _$CreatePurchaseOrderRequestCopyWithImpl<$Res>
    implements $CreatePurchaseOrderRequestCopyWith<$Res> {
  _$CreatePurchaseOrderRequestCopyWithImpl(this._self, this._then);

  final CreatePurchaseOrderRequest _self;
  final $Res Function(CreatePurchaseOrderRequest) _then;

/// Create a copy of CreatePurchaseOrderRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? clientId = null,Object? supplierId = null,Object? lines = null,Object? orderDate = freezed,Object? expectedDeliveryDate = freezed,Object? purchaseOrderNumber = freezed,Object? note = freezed,}) {
  return _then(_self.copyWith(
clientId: null == clientId ? _self.clientId : clientId // ignore: cast_nullable_to_non_nullable
as String,supplierId: null == supplierId ? _self.supplierId : supplierId // ignore: cast_nullable_to_non_nullable
as String,lines: null == lines ? _self.lines : lines // ignore: cast_nullable_to_non_nullable
as List<PurchaseOrderLineRequest>,orderDate: freezed == orderDate ? _self.orderDate : orderDate // ignore: cast_nullable_to_non_nullable
as DateTime?,expectedDeliveryDate: freezed == expectedDeliveryDate ? _self.expectedDeliveryDate : expectedDeliveryDate // ignore: cast_nullable_to_non_nullable
as DateTime?,purchaseOrderNumber: freezed == purchaseOrderNumber ? _self.purchaseOrderNumber : purchaseOrderNumber // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _CreatePurchaseOrderRequest implements CreatePurchaseOrderRequest {
  const _CreatePurchaseOrderRequest({required this.clientId, required this.supplierId, required final  List<PurchaseOrderLineRequest> lines, this.orderDate, this.expectedDeliveryDate, this.purchaseOrderNumber, this.note}): _lines = lines;
  factory _CreatePurchaseOrderRequest.fromJson(Map<String, dynamic> json) => _$CreatePurchaseOrderRequestFromJson(json);

/// Identifiant généré par le client : un renvoi des mêmes demandes donne 200 et le même bon.
@override final  String clientId;
/// Fournisseur du catalogue, actif (422 `FOURNISSEUR_INACTIF` sinon).
@override final  String supplierId;
/// 1 à 50 demandes distinctes du chantier.
 final  List<PurchaseOrderLineRequest> _lines;
/// 1 à 50 demandes distinctes du chantier.
@override List<PurchaseOrderLineRequest> get lines {
  if (_lines is EqualUnmodifiableListView) return _lines;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_lines);
}

/// Date de commande complète, pas dans le futur (heure d'Algérie).
@override final  DateTime? orderDate;
/// Livraison prévue de toutes les demandes du bon, complète et pas avant la date de commande.
@override final  DateTime? expectedDeliveryDate;
/// Référence externe (comptabilité, bon papier), 50 caractères au plus ; donnée commerciale.
@override final  String? purchaseOrderNumber;
/// Remarque (200 caractères au plus), visible du chantier : aucun prix.
@override final  String? note;

/// Create a copy of CreatePurchaseOrderRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CreatePurchaseOrderRequestCopyWith<_CreatePurchaseOrderRequest> get copyWith => __$CreatePurchaseOrderRequestCopyWithImpl<_CreatePurchaseOrderRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CreatePurchaseOrderRequestToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CreatePurchaseOrderRequest&&(identical(other.clientId, clientId) || other.clientId == clientId)&&(identical(other.supplierId, supplierId) || other.supplierId == supplierId)&&const DeepCollectionEquality().equals(other._lines, _lines)&&(identical(other.orderDate, orderDate) || other.orderDate == orderDate)&&(identical(other.expectedDeliveryDate, expectedDeliveryDate) || other.expectedDeliveryDate == expectedDeliveryDate)&&(identical(other.purchaseOrderNumber, purchaseOrderNumber) || other.purchaseOrderNumber == purchaseOrderNumber)&&(identical(other.note, note) || other.note == note));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,clientId,supplierId,const DeepCollectionEquality().hash(_lines),orderDate,expectedDeliveryDate,purchaseOrderNumber,note);

@override
String toString() {
  return 'CreatePurchaseOrderRequest(clientId: $clientId, supplierId: $supplierId, lines: $lines, orderDate: $orderDate, expectedDeliveryDate: $expectedDeliveryDate, purchaseOrderNumber: $purchaseOrderNumber, note: $note)';
}


}

/// @nodoc
abstract mixin class _$CreatePurchaseOrderRequestCopyWith<$Res> implements $CreatePurchaseOrderRequestCopyWith<$Res> {
  factory _$CreatePurchaseOrderRequestCopyWith(_CreatePurchaseOrderRequest value, $Res Function(_CreatePurchaseOrderRequest) _then) = __$CreatePurchaseOrderRequestCopyWithImpl;
@override @useResult
$Res call({
 String clientId, String supplierId, List<PurchaseOrderLineRequest> lines, DateTime? orderDate, DateTime? expectedDeliveryDate, String? purchaseOrderNumber, String? note
});



}
/// @nodoc
class __$CreatePurchaseOrderRequestCopyWithImpl<$Res>
    implements _$CreatePurchaseOrderRequestCopyWith<$Res> {
  __$CreatePurchaseOrderRequestCopyWithImpl(this._self, this._then);

  final _CreatePurchaseOrderRequest _self;
  final $Res Function(_CreatePurchaseOrderRequest) _then;

/// Create a copy of CreatePurchaseOrderRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? clientId = null,Object? supplierId = null,Object? lines = null,Object? orderDate = freezed,Object? expectedDeliveryDate = freezed,Object? purchaseOrderNumber = freezed,Object? note = freezed,}) {
  return _then(_CreatePurchaseOrderRequest(
clientId: null == clientId ? _self.clientId : clientId // ignore: cast_nullable_to_non_nullable
as String,supplierId: null == supplierId ? _self.supplierId : supplierId // ignore: cast_nullable_to_non_nullable
as String,lines: null == lines ? _self._lines : lines // ignore: cast_nullable_to_non_nullable
as List<PurchaseOrderLineRequest>,orderDate: freezed == orderDate ? _self.orderDate : orderDate // ignore: cast_nullable_to_non_nullable
as DateTime?,expectedDeliveryDate: freezed == expectedDeliveryDate ? _self.expectedDeliveryDate : expectedDeliveryDate // ignore: cast_nullable_to_non_nullable
as DateTime?,purchaseOrderNumber: freezed == purchaseOrderNumber ? _self.purchaseOrderNumber : purchaseOrderNumber // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
