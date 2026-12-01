// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'create_tier_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CreateTierRequest {

/// Nom complet.
 String get fullName;/// Métiers de la personne : au moins un.
 List<String> get tradeIds;/// Identifiant généré par le client : le même envoi répété ne crée qu'une personne.
 String? get clientId;/// Téléphone au format algérien (facultatif).
 String? get phone;/// Wilaya (facultative ; obligatoire si une commune est donnée).
 String? get wilaya;/// Commune (facultative).
 String? get commune;/// Rue, cité ou lieu-dit (facultatif).
 String? get address;/// Remarque (facultative).
 String? get note;
/// Create a copy of CreateTierRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CreateTierRequestCopyWith<CreateTierRequest> get copyWith => _$CreateTierRequestCopyWithImpl<CreateTierRequest>(this as CreateTierRequest, _$identity);

  /// Serializes this CreateTierRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CreateTierRequest&&(identical(other.fullName, fullName) || other.fullName == fullName)&&const DeepCollectionEquality().equals(other.tradeIds, tradeIds)&&(identical(other.clientId, clientId) || other.clientId == clientId)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.wilaya, wilaya) || other.wilaya == wilaya)&&(identical(other.commune, commune) || other.commune == commune)&&(identical(other.address, address) || other.address == address)&&(identical(other.note, note) || other.note == note));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,fullName,const DeepCollectionEquality().hash(tradeIds),clientId,phone,wilaya,commune,address,note);

@override
String toString() {
  return 'CreateTierRequest(fullName: $fullName, tradeIds: $tradeIds, clientId: $clientId, phone: $phone, wilaya: $wilaya, commune: $commune, address: $address, note: $note)';
}


}

/// @nodoc
abstract mixin class $CreateTierRequestCopyWith<$Res>  {
  factory $CreateTierRequestCopyWith(CreateTierRequest value, $Res Function(CreateTierRequest) _then) = _$CreateTierRequestCopyWithImpl;
@useResult
$Res call({
 String fullName, List<String> tradeIds, String? clientId, String? phone, String? wilaya, String? commune, String? address, String? note
});



}
/// @nodoc
class _$CreateTierRequestCopyWithImpl<$Res>
    implements $CreateTierRequestCopyWith<$Res> {
  _$CreateTierRequestCopyWithImpl(this._self, this._then);

  final CreateTierRequest _self;
  final $Res Function(CreateTierRequest) _then;

/// Create a copy of CreateTierRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? fullName = null,Object? tradeIds = null,Object? clientId = freezed,Object? phone = freezed,Object? wilaya = freezed,Object? commune = freezed,Object? address = freezed,Object? note = freezed,}) {
  return _then(_self.copyWith(
fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,tradeIds: null == tradeIds ? _self.tradeIds : tradeIds // ignore: cast_nullable_to_non_nullable
as List<String>,clientId: freezed == clientId ? _self.clientId : clientId // ignore: cast_nullable_to_non_nullable
as String?,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,wilaya: freezed == wilaya ? _self.wilaya : wilaya // ignore: cast_nullable_to_non_nullable
as String?,commune: freezed == commune ? _self.commune : commune // ignore: cast_nullable_to_non_nullable
as String?,address: freezed == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _CreateTierRequest implements CreateTierRequest {
  const _CreateTierRequest({required this.fullName, required final  List<String> tradeIds, this.clientId, this.phone, this.wilaya, this.commune, this.address, this.note}): _tradeIds = tradeIds;
  factory _CreateTierRequest.fromJson(Map<String, dynamic> json) => _$CreateTierRequestFromJson(json);

/// Nom complet.
@override final  String fullName;
/// Métiers de la personne : au moins un.
 final  List<String> _tradeIds;
/// Métiers de la personne : au moins un.
@override List<String> get tradeIds {
  if (_tradeIds is EqualUnmodifiableListView) return _tradeIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_tradeIds);
}

/// Identifiant généré par le client : le même envoi répété ne crée qu'une personne.
@override final  String? clientId;
/// Téléphone au format algérien (facultatif).
@override final  String? phone;
/// Wilaya (facultative ; obligatoire si une commune est donnée).
@override final  String? wilaya;
/// Commune (facultative).
@override final  String? commune;
/// Rue, cité ou lieu-dit (facultatif).
@override final  String? address;
/// Remarque (facultative).
@override final  String? note;

/// Create a copy of CreateTierRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CreateTierRequestCopyWith<_CreateTierRequest> get copyWith => __$CreateTierRequestCopyWithImpl<_CreateTierRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CreateTierRequestToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CreateTierRequest&&(identical(other.fullName, fullName) || other.fullName == fullName)&&const DeepCollectionEquality().equals(other._tradeIds, _tradeIds)&&(identical(other.clientId, clientId) || other.clientId == clientId)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.wilaya, wilaya) || other.wilaya == wilaya)&&(identical(other.commune, commune) || other.commune == commune)&&(identical(other.address, address) || other.address == address)&&(identical(other.note, note) || other.note == note));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,fullName,const DeepCollectionEquality().hash(_tradeIds),clientId,phone,wilaya,commune,address,note);

@override
String toString() {
  return 'CreateTierRequest(fullName: $fullName, tradeIds: $tradeIds, clientId: $clientId, phone: $phone, wilaya: $wilaya, commune: $commune, address: $address, note: $note)';
}


}

/// @nodoc
abstract mixin class _$CreateTierRequestCopyWith<$Res> implements $CreateTierRequestCopyWith<$Res> {
  factory _$CreateTierRequestCopyWith(_CreateTierRequest value, $Res Function(_CreateTierRequest) _then) = __$CreateTierRequestCopyWithImpl;
@override @useResult
$Res call({
 String fullName, List<String> tradeIds, String? clientId, String? phone, String? wilaya, String? commune, String? address, String? note
});



}
/// @nodoc
class __$CreateTierRequestCopyWithImpl<$Res>
    implements _$CreateTierRequestCopyWith<$Res> {
  __$CreateTierRequestCopyWithImpl(this._self, this._then);

  final _CreateTierRequest _self;
  final $Res Function(_CreateTierRequest) _then;

/// Create a copy of CreateTierRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? fullName = null,Object? tradeIds = null,Object? clientId = freezed,Object? phone = freezed,Object? wilaya = freezed,Object? commune = freezed,Object? address = freezed,Object? note = freezed,}) {
  return _then(_CreateTierRequest(
fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,tradeIds: null == tradeIds ? _self._tradeIds : tradeIds // ignore: cast_nullable_to_non_nullable
as List<String>,clientId: freezed == clientId ? _self.clientId : clientId // ignore: cast_nullable_to_non_nullable
as String?,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,wilaya: freezed == wilaya ? _self.wilaya : wilaya // ignore: cast_nullable_to_non_nullable
as String?,commune: freezed == commune ? _self.commune : commune // ignore: cast_nullable_to_non_nullable
as String?,address: freezed == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
