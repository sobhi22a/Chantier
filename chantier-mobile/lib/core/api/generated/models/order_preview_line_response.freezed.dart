// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'order_preview_line_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$OrderPreviewLineResponse {

 String get requestId;/// Produit du catalogue ; absent d'une demande au nom libre.
 String? get productId;/// Code qui empêche de commander (`PRIX_PRODUIT_MANQUANT`, `PRODUIT_HORS_CATALOGUE`...) ; absent si la ligne est commandable.
 String? get blocker;/// Prix et montant ; absent sans `Prices.View` ou sans prix.
 OrderPreviewLineCommercialResponse? get commercial;
/// Create a copy of OrderPreviewLineResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OrderPreviewLineResponseCopyWith<OrderPreviewLineResponse> get copyWith => _$OrderPreviewLineResponseCopyWithImpl<OrderPreviewLineResponse>(this as OrderPreviewLineResponse, _$identity);

  /// Serializes this OrderPreviewLineResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OrderPreviewLineResponse&&(identical(other.requestId, requestId) || other.requestId == requestId)&&(identical(other.productId, productId) || other.productId == productId)&&(identical(other.blocker, blocker) || other.blocker == blocker)&&(identical(other.commercial, commercial) || other.commercial == commercial));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,requestId,productId,blocker,commercial);

@override
String toString() {
  return 'OrderPreviewLineResponse(requestId: $requestId, productId: $productId, blocker: $blocker, commercial: $commercial)';
}


}

/// @nodoc
abstract mixin class $OrderPreviewLineResponseCopyWith<$Res>  {
  factory $OrderPreviewLineResponseCopyWith(OrderPreviewLineResponse value, $Res Function(OrderPreviewLineResponse) _then) = _$OrderPreviewLineResponseCopyWithImpl;
@useResult
$Res call({
 String requestId, String? productId, String? blocker, OrderPreviewLineCommercialResponse? commercial
});



}
/// @nodoc
class _$OrderPreviewLineResponseCopyWithImpl<$Res>
    implements $OrderPreviewLineResponseCopyWith<$Res> {
  _$OrderPreviewLineResponseCopyWithImpl(this._self, this._then);

  final OrderPreviewLineResponse _self;
  final $Res Function(OrderPreviewLineResponse) _then;

/// Create a copy of OrderPreviewLineResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? requestId = null,Object? productId = freezed,Object? blocker = freezed,Object? commercial = freezed,}) {
  return _then(_self.copyWith(
requestId: null == requestId ? _self.requestId : requestId // ignore: cast_nullable_to_non_nullable
as String,productId: freezed == productId ? _self.productId : productId // ignore: cast_nullable_to_non_nullable
as String?,blocker: freezed == blocker ? _self.blocker : blocker // ignore: cast_nullable_to_non_nullable
as String?,commercial: freezed == commercial ? _self.commercial : commercial // ignore: cast_nullable_to_non_nullable
as OrderPreviewLineCommercialResponse?,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _OrderPreviewLineResponse implements OrderPreviewLineResponse {
  const _OrderPreviewLineResponse({required this.requestId, this.productId, this.blocker, this.commercial});
  factory _OrderPreviewLineResponse.fromJson(Map<String, dynamic> json) => _$OrderPreviewLineResponseFromJson(json);

@override final  String requestId;
/// Produit du catalogue ; absent d'une demande au nom libre.
@override final  String? productId;
/// Code qui empêche de commander (`PRIX_PRODUIT_MANQUANT`, `PRODUIT_HORS_CATALOGUE`...) ; absent si la ligne est commandable.
@override final  String? blocker;
/// Prix et montant ; absent sans `Prices.View` ou sans prix.
@override final  OrderPreviewLineCommercialResponse? commercial;

/// Create a copy of OrderPreviewLineResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OrderPreviewLineResponseCopyWith<_OrderPreviewLineResponse> get copyWith => __$OrderPreviewLineResponseCopyWithImpl<_OrderPreviewLineResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$OrderPreviewLineResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _OrderPreviewLineResponse&&(identical(other.requestId, requestId) || other.requestId == requestId)&&(identical(other.productId, productId) || other.productId == productId)&&(identical(other.blocker, blocker) || other.blocker == blocker)&&(identical(other.commercial, commercial) || other.commercial == commercial));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,requestId,productId,blocker,commercial);

@override
String toString() {
  return 'OrderPreviewLineResponse(requestId: $requestId, productId: $productId, blocker: $blocker, commercial: $commercial)';
}


}

/// @nodoc
abstract mixin class _$OrderPreviewLineResponseCopyWith<$Res> implements $OrderPreviewLineResponseCopyWith<$Res> {
  factory _$OrderPreviewLineResponseCopyWith(_OrderPreviewLineResponse value, $Res Function(_OrderPreviewLineResponse) _then) = __$OrderPreviewLineResponseCopyWithImpl;
@override @useResult
$Res call({
 String requestId, String? productId, String? blocker, OrderPreviewLineCommercialResponse? commercial
});



}
/// @nodoc
class __$OrderPreviewLineResponseCopyWithImpl<$Res>
    implements _$OrderPreviewLineResponseCopyWith<$Res> {
  __$OrderPreviewLineResponseCopyWithImpl(this._self, this._then);

  final _OrderPreviewLineResponse _self;
  final $Res Function(_OrderPreviewLineResponse) _then;

/// Create a copy of OrderPreviewLineResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? requestId = null,Object? productId = freezed,Object? blocker = freezed,Object? commercial = freezed,}) {
  return _then(_OrderPreviewLineResponse(
requestId: null == requestId ? _self.requestId : requestId // ignore: cast_nullable_to_non_nullable
as String,productId: freezed == productId ? _self.productId : productId // ignore: cast_nullable_to_non_nullable
as String?,blocker: freezed == blocker ? _self.blocker : blocker // ignore: cast_nullable_to_non_nullable
as String?,commercial: freezed == commercial ? _self.commercial : commercial // ignore: cast_nullable_to_non_nullable
as OrderPreviewLineCommercialResponse?,
  ));
}


}

// dart format on
