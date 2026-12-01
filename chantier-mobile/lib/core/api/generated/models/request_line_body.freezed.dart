// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'request_line_body.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$RequestLineBody {

/// Quantité demandée avec son unité.
 QuantityBody? get quantity;/// Produit du catalogue (actif). Exactement un de `productId` et `freeProductName`.
 String? get productId;/// « Autre produit » : nom libre de 3 à 100 caractères.
 String? get freeProductName;/// Zone du chantier (facultative).
 String? get zoneId;/// Date de besoin complète (« pour le »).
 DateTime? get neededBy;/// `Normal` (défaut), `Urgent` ou `Blocking`.
 Priority? get priority;/// Usage ou remarque de la ligne (200 caractères au plus).
 String? get note;
/// Create a copy of RequestLineBody
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RequestLineBodyCopyWith<RequestLineBody> get copyWith => _$RequestLineBodyCopyWithImpl<RequestLineBody>(this as RequestLineBody, _$identity);

  /// Serializes this RequestLineBody to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RequestLineBody&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.productId, productId) || other.productId == productId)&&(identical(other.freeProductName, freeProductName) || other.freeProductName == freeProductName)&&(identical(other.zoneId, zoneId) || other.zoneId == zoneId)&&(identical(other.neededBy, neededBy) || other.neededBy == neededBy)&&(identical(other.priority, priority) || other.priority == priority)&&(identical(other.note, note) || other.note == note));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,quantity,productId,freeProductName,zoneId,neededBy,priority,note);

@override
String toString() {
  return 'RequestLineBody(quantity: $quantity, productId: $productId, freeProductName: $freeProductName, zoneId: $zoneId, neededBy: $neededBy, priority: $priority, note: $note)';
}


}

/// @nodoc
abstract mixin class $RequestLineBodyCopyWith<$Res>  {
  factory $RequestLineBodyCopyWith(RequestLineBody value, $Res Function(RequestLineBody) _then) = _$RequestLineBodyCopyWithImpl;
@useResult
$Res call({
 QuantityBody? quantity, String? productId, String? freeProductName, String? zoneId, DateTime? neededBy, Priority? priority, String? note
});



}
/// @nodoc
class _$RequestLineBodyCopyWithImpl<$Res>
    implements $RequestLineBodyCopyWith<$Res> {
  _$RequestLineBodyCopyWithImpl(this._self, this._then);

  final RequestLineBody _self;
  final $Res Function(RequestLineBody) _then;

/// Create a copy of RequestLineBody
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? quantity = freezed,Object? productId = freezed,Object? freeProductName = freezed,Object? zoneId = freezed,Object? neededBy = freezed,Object? priority = freezed,Object? note = freezed,}) {
  return _then(_self.copyWith(
quantity: freezed == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as QuantityBody?,productId: freezed == productId ? _self.productId : productId // ignore: cast_nullable_to_non_nullable
as String?,freeProductName: freezed == freeProductName ? _self.freeProductName : freeProductName // ignore: cast_nullable_to_non_nullable
as String?,zoneId: freezed == zoneId ? _self.zoneId : zoneId // ignore: cast_nullable_to_non_nullable
as String?,neededBy: freezed == neededBy ? _self.neededBy : neededBy // ignore: cast_nullable_to_non_nullable
as DateTime?,priority: freezed == priority ? _self.priority : priority // ignore: cast_nullable_to_non_nullable
as Priority?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _RequestLineBody implements RequestLineBody {
  const _RequestLineBody({required this.quantity, this.productId, this.freeProductName, this.zoneId, this.neededBy, this.priority, this.note});
  factory _RequestLineBody.fromJson(Map<String, dynamic> json) => _$RequestLineBodyFromJson(json);

/// Quantité demandée avec son unité.
@override final  QuantityBody? quantity;
/// Produit du catalogue (actif). Exactement un de `productId` et `freeProductName`.
@override final  String? productId;
/// « Autre produit » : nom libre de 3 à 100 caractères.
@override final  String? freeProductName;
/// Zone du chantier (facultative).
@override final  String? zoneId;
/// Date de besoin complète (« pour le »).
@override final  DateTime? neededBy;
/// `Normal` (défaut), `Urgent` ou `Blocking`.
@override final  Priority? priority;
/// Usage ou remarque de la ligne (200 caractères au plus).
@override final  String? note;

/// Create a copy of RequestLineBody
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RequestLineBodyCopyWith<_RequestLineBody> get copyWith => __$RequestLineBodyCopyWithImpl<_RequestLineBody>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RequestLineBodyToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _RequestLineBody&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.productId, productId) || other.productId == productId)&&(identical(other.freeProductName, freeProductName) || other.freeProductName == freeProductName)&&(identical(other.zoneId, zoneId) || other.zoneId == zoneId)&&(identical(other.neededBy, neededBy) || other.neededBy == neededBy)&&(identical(other.priority, priority) || other.priority == priority)&&(identical(other.note, note) || other.note == note));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,quantity,productId,freeProductName,zoneId,neededBy,priority,note);

@override
String toString() {
  return 'RequestLineBody(quantity: $quantity, productId: $productId, freeProductName: $freeProductName, zoneId: $zoneId, neededBy: $neededBy, priority: $priority, note: $note)';
}


}

/// @nodoc
abstract mixin class _$RequestLineBodyCopyWith<$Res> implements $RequestLineBodyCopyWith<$Res> {
  factory _$RequestLineBodyCopyWith(_RequestLineBody value, $Res Function(_RequestLineBody) _then) = __$RequestLineBodyCopyWithImpl;
@override @useResult
$Res call({
 QuantityBody? quantity, String? productId, String? freeProductName, String? zoneId, DateTime? neededBy, Priority? priority, String? note
});



}
/// @nodoc
class __$RequestLineBodyCopyWithImpl<$Res>
    implements _$RequestLineBodyCopyWith<$Res> {
  __$RequestLineBodyCopyWithImpl(this._self, this._then);

  final _RequestLineBody _self;
  final $Res Function(_RequestLineBody) _then;

/// Create a copy of RequestLineBody
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? quantity = freezed,Object? productId = freezed,Object? freeProductName = freezed,Object? zoneId = freezed,Object? neededBy = freezed,Object? priority = freezed,Object? note = freezed,}) {
  return _then(_RequestLineBody(
quantity: freezed == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as QuantityBody?,productId: freezed == productId ? _self.productId : productId // ignore: cast_nullable_to_non_nullable
as String?,freeProductName: freezed == freeProductName ? _self.freeProductName : freeProductName // ignore: cast_nullable_to_non_nullable
as String?,zoneId: freezed == zoneId ? _self.zoneId : zoneId // ignore: cast_nullable_to_non_nullable
as String?,neededBy: freezed == neededBy ? _self.neededBy : neededBy // ignore: cast_nullable_to_non_nullable
as DateTime?,priority: freezed == priority ? _self.priority : priority // ignore: cast_nullable_to_non_nullable
as Priority?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
