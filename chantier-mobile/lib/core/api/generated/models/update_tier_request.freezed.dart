// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'update_tier_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$UpdateTierRequest {

/// Version lue avec la personne ; une version périmée donne 409 `CONFLIT_VERSION`.
 String get version;/// Nom complet.
 String get fullName;/// Métiers de la personne : au moins un.
 List<String> get tradeIds;/// Téléphone au format algérien (facultatif).
 String? get phone;/// Wilaya (facultative ; obligatoire si une commune est donnée).
 String? get wilaya;/// Commune (facultative).
 String? get commune;/// Rue, cité ou lieu-dit (facultatif).
 String? get address;/// Remarque (facultative).
 String? get note;
/// Create a copy of UpdateTierRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UpdateTierRequestCopyWith<UpdateTierRequest> get copyWith => _$UpdateTierRequestCopyWithImpl<UpdateTierRequest>(this as UpdateTierRequest, _$identity);

  /// Serializes this UpdateTierRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UpdateTierRequest&&(identical(other.version, version) || other.version == version)&&(identical(other.fullName, fullName) || other.fullName == fullName)&&const DeepCollectionEquality().equals(other.tradeIds, tradeIds)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.wilaya, wilaya) || other.wilaya == wilaya)&&(identical(other.commune, commune) || other.commune == commune)&&(identical(other.address, address) || other.address == address)&&(identical(other.note, note) || other.note == note));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,version,fullName,const DeepCollectionEquality().hash(tradeIds),phone,wilaya,commune,address,note);

@override
String toString() {
  return 'UpdateTierRequest(version: $version, fullName: $fullName, tradeIds: $tradeIds, phone: $phone, wilaya: $wilaya, commune: $commune, address: $address, note: $note)';
}


}

/// @nodoc
abstract mixin class $UpdateTierRequestCopyWith<$Res>  {
  factory $UpdateTierRequestCopyWith(UpdateTierRequest value, $Res Function(UpdateTierRequest) _then) = _$UpdateTierRequestCopyWithImpl;
@useResult
$Res call({
 String version, String fullName, List<String> tradeIds, String? phone, String? wilaya, String? commune, String? address, String? note
});



}
/// @nodoc
class _$UpdateTierRequestCopyWithImpl<$Res>
    implements $UpdateTierRequestCopyWith<$Res> {
  _$UpdateTierRequestCopyWithImpl(this._self, this._then);

  final UpdateTierRequest _self;
  final $Res Function(UpdateTierRequest) _then;

/// Create a copy of UpdateTierRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? version = null,Object? fullName = null,Object? tradeIds = null,Object? phone = freezed,Object? wilaya = freezed,Object? commune = freezed,Object? address = freezed,Object? note = freezed,}) {
  return _then(_self.copyWith(
version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,tradeIds: null == tradeIds ? _self.tradeIds : tradeIds // ignore: cast_nullable_to_non_nullable
as List<String>,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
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

class _UpdateTierRequest implements UpdateTierRequest {
  const _UpdateTierRequest({required this.version, required this.fullName, required final  List<String> tradeIds, this.phone, this.wilaya, this.commune, this.address, this.note}): _tradeIds = tradeIds;
  factory _UpdateTierRequest.fromJson(Map<String, dynamic> json) => _$UpdateTierRequestFromJson(json);

/// Version lue avec la personne ; une version périmée donne 409 `CONFLIT_VERSION`.
@override final  String version;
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

/// Create a copy of UpdateTierRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UpdateTierRequestCopyWith<_UpdateTierRequest> get copyWith => __$UpdateTierRequestCopyWithImpl<_UpdateTierRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UpdateTierRequestToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _UpdateTierRequest&&(identical(other.version, version) || other.version == version)&&(identical(other.fullName, fullName) || other.fullName == fullName)&&const DeepCollectionEquality().equals(other._tradeIds, _tradeIds)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.wilaya, wilaya) || other.wilaya == wilaya)&&(identical(other.commune, commune) || other.commune == commune)&&(identical(other.address, address) || other.address == address)&&(identical(other.note, note) || other.note == note));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,version,fullName,const DeepCollectionEquality().hash(_tradeIds),phone,wilaya,commune,address,note);

@override
String toString() {
  return 'UpdateTierRequest(version: $version, fullName: $fullName, tradeIds: $tradeIds, phone: $phone, wilaya: $wilaya, commune: $commune, address: $address, note: $note)';
}


}

/// @nodoc
abstract mixin class _$UpdateTierRequestCopyWith<$Res> implements $UpdateTierRequestCopyWith<$Res> {
  factory _$UpdateTierRequestCopyWith(_UpdateTierRequest value, $Res Function(_UpdateTierRequest) _then) = __$UpdateTierRequestCopyWithImpl;
@override @useResult
$Res call({
 String version, String fullName, List<String> tradeIds, String? phone, String? wilaya, String? commune, String? address, String? note
});



}
/// @nodoc
class __$UpdateTierRequestCopyWithImpl<$Res>
    implements _$UpdateTierRequestCopyWith<$Res> {
  __$UpdateTierRequestCopyWithImpl(this._self, this._then);

  final _UpdateTierRequest _self;
  final $Res Function(_UpdateTierRequest) _then;

/// Create a copy of UpdateTierRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? version = null,Object? fullName = null,Object? tradeIds = null,Object? phone = freezed,Object? wilaya = freezed,Object? commune = freezed,Object? address = freezed,Object? note = freezed,}) {
  return _then(_UpdateTierRequest(
version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,tradeIds: null == tradeIds ? _self._tradeIds : tradeIds // ignore: cast_nullable_to_non_nullable
as List<String>,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,wilaya: freezed == wilaya ? _self.wilaya : wilaya // ignore: cast_nullable_to_non_nullable
as String?,commune: freezed == commune ? _self.commune : commune // ignore: cast_nullable_to_non_nullable
as String?,address: freezed == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
