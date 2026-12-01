// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'request_template_line_body.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$RequestTemplateLineBody {

/// Quantité avec son unité.
 QuantityBody? get quantity;/// Produit du catalogue (actif). Exactement un de `productId` et `freeProductName`.
 String? get productId;/// « Autre produit » : nom libre de 3 à 100 caractères.
 String? get freeProductName;
/// Create a copy of RequestTemplateLineBody
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RequestTemplateLineBodyCopyWith<RequestTemplateLineBody> get copyWith => _$RequestTemplateLineBodyCopyWithImpl<RequestTemplateLineBody>(this as RequestTemplateLineBody, _$identity);

  /// Serializes this RequestTemplateLineBody to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RequestTemplateLineBody&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.productId, productId) || other.productId == productId)&&(identical(other.freeProductName, freeProductName) || other.freeProductName == freeProductName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,quantity,productId,freeProductName);

@override
String toString() {
  return 'RequestTemplateLineBody(quantity: $quantity, productId: $productId, freeProductName: $freeProductName)';
}


}

/// @nodoc
abstract mixin class $RequestTemplateLineBodyCopyWith<$Res>  {
  factory $RequestTemplateLineBodyCopyWith(RequestTemplateLineBody value, $Res Function(RequestTemplateLineBody) _then) = _$RequestTemplateLineBodyCopyWithImpl;
@useResult
$Res call({
 QuantityBody? quantity, String? productId, String? freeProductName
});



}
/// @nodoc
class _$RequestTemplateLineBodyCopyWithImpl<$Res>
    implements $RequestTemplateLineBodyCopyWith<$Res> {
  _$RequestTemplateLineBodyCopyWithImpl(this._self, this._then);

  final RequestTemplateLineBody _self;
  final $Res Function(RequestTemplateLineBody) _then;

/// Create a copy of RequestTemplateLineBody
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? quantity = freezed,Object? productId = freezed,Object? freeProductName = freezed,}) {
  return _then(_self.copyWith(
quantity: freezed == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as QuantityBody?,productId: freezed == productId ? _self.productId : productId // ignore: cast_nullable_to_non_nullable
as String?,freeProductName: freezed == freeProductName ? _self.freeProductName : freeProductName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _RequestTemplateLineBody implements RequestTemplateLineBody {
  const _RequestTemplateLineBody({required this.quantity, this.productId, this.freeProductName});
  factory _RequestTemplateLineBody.fromJson(Map<String, dynamic> json) => _$RequestTemplateLineBodyFromJson(json);

/// Quantité avec son unité.
@override final  QuantityBody? quantity;
/// Produit du catalogue (actif). Exactement un de `productId` et `freeProductName`.
@override final  String? productId;
/// « Autre produit » : nom libre de 3 à 100 caractères.
@override final  String? freeProductName;

/// Create a copy of RequestTemplateLineBody
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RequestTemplateLineBodyCopyWith<_RequestTemplateLineBody> get copyWith => __$RequestTemplateLineBodyCopyWithImpl<_RequestTemplateLineBody>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RequestTemplateLineBodyToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _RequestTemplateLineBody&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.productId, productId) || other.productId == productId)&&(identical(other.freeProductName, freeProductName) || other.freeProductName == freeProductName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,quantity,productId,freeProductName);

@override
String toString() {
  return 'RequestTemplateLineBody(quantity: $quantity, productId: $productId, freeProductName: $freeProductName)';
}


}

/// @nodoc
abstract mixin class _$RequestTemplateLineBodyCopyWith<$Res> implements $RequestTemplateLineBodyCopyWith<$Res> {
  factory _$RequestTemplateLineBodyCopyWith(_RequestTemplateLineBody value, $Res Function(_RequestTemplateLineBody) _then) = __$RequestTemplateLineBodyCopyWithImpl;
@override @useResult
$Res call({
 QuantityBody? quantity, String? productId, String? freeProductName
});



}
/// @nodoc
class __$RequestTemplateLineBodyCopyWithImpl<$Res>
    implements _$RequestTemplateLineBodyCopyWith<$Res> {
  __$RequestTemplateLineBodyCopyWithImpl(this._self, this._then);

  final _RequestTemplateLineBody _self;
  final $Res Function(_RequestTemplateLineBody) _then;

/// Create a copy of RequestTemplateLineBody
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? quantity = freezed,Object? productId = freezed,Object? freeProductName = freezed,}) {
  return _then(_RequestTemplateLineBody(
quantity: freezed == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as QuantityBody?,productId: freezed == productId ? _self.productId : productId // ignore: cast_nullable_to_non_nullable
as String?,freeProductName: freezed == freeProductName ? _self.freeProductName : freeProductName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
