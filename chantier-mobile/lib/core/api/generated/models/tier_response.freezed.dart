// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'tier_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$TierResponse {

 String get id; String get fullName; String? get address; String? get wilaya; String? get commune; String? get note;/// Métiers de la personne (au moins un).
 List<TierTradeResponse> get trades; bool get isActive; DateTime? get deactivatedAt; String get version; DateTime get createdAt; String? get createdByName; DateTime? get updatedAt; String? get updatedByName;/// Téléphone au format algérien ; donnée personnelle.
 String? get phone;
/// Create a copy of TierResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TierResponseCopyWith<TierResponse> get copyWith => _$TierResponseCopyWithImpl<TierResponse>(this as TierResponse, _$identity);

  /// Serializes this TierResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TierResponse&&(identical(other.id, id) || other.id == id)&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.address, address) || other.address == address)&&(identical(other.wilaya, wilaya) || other.wilaya == wilaya)&&(identical(other.commune, commune) || other.commune == commune)&&(identical(other.note, note) || other.note == note)&&const DeepCollectionEquality().equals(other.trades, trades)&&(identical(other.isActive, isActive) || other.isActive == isActive)&&(identical(other.deactivatedAt, deactivatedAt) || other.deactivatedAt == deactivatedAt)&&(identical(other.version, version) || other.version == version)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.createdByName, createdByName) || other.createdByName == createdByName)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.updatedByName, updatedByName) || other.updatedByName == updatedByName)&&(identical(other.phone, phone) || other.phone == phone));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,fullName,address,wilaya,commune,note,const DeepCollectionEquality().hash(trades),isActive,deactivatedAt,version,createdAt,createdByName,updatedAt,updatedByName,phone);

@override
String toString() {
  return 'TierResponse(id: $id, fullName: $fullName, address: $address, wilaya: $wilaya, commune: $commune, note: $note, trades: $trades, isActive: $isActive, deactivatedAt: $deactivatedAt, version: $version, createdAt: $createdAt, createdByName: $createdByName, updatedAt: $updatedAt, updatedByName: $updatedByName, phone: $phone)';
}


}

/// @nodoc
abstract mixin class $TierResponseCopyWith<$Res>  {
  factory $TierResponseCopyWith(TierResponse value, $Res Function(TierResponse) _then) = _$TierResponseCopyWithImpl;
@useResult
$Res call({
 String id, String fullName, String? address, String? wilaya, String? commune, String? note, List<TierTradeResponse> trades, bool isActive, DateTime? deactivatedAt, String version, DateTime createdAt, String? createdByName, DateTime? updatedAt, String? updatedByName, String? phone
});



}
/// @nodoc
class _$TierResponseCopyWithImpl<$Res>
    implements $TierResponseCopyWith<$Res> {
  _$TierResponseCopyWithImpl(this._self, this._then);

  final TierResponse _self;
  final $Res Function(TierResponse) _then;

/// Create a copy of TierResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? fullName = null,Object? address = freezed,Object? wilaya = freezed,Object? commune = freezed,Object? note = freezed,Object? trades = null,Object? isActive = null,Object? deactivatedAt = freezed,Object? version = null,Object? createdAt = null,Object? createdByName = freezed,Object? updatedAt = freezed,Object? updatedByName = freezed,Object? phone = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,address: freezed == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String?,wilaya: freezed == wilaya ? _self.wilaya : wilaya // ignore: cast_nullable_to_non_nullable
as String?,commune: freezed == commune ? _self.commune : commune // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,trades: null == trades ? _self.trades : trades // ignore: cast_nullable_to_non_nullable
as List<TierTradeResponse>,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,deactivatedAt: freezed == deactivatedAt ? _self.deactivatedAt : deactivatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,createdByName: freezed == createdByName ? _self.createdByName : createdByName // ignore: cast_nullable_to_non_nullable
as String?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedByName: freezed == updatedByName ? _self.updatedByName : updatedByName // ignore: cast_nullable_to_non_nullable
as String?,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _TierResponse implements TierResponse {
  const _TierResponse({required this.id, required this.fullName, required this.address, required this.wilaya, required this.commune, required this.note, required final  List<TierTradeResponse> trades, required this.isActive, required this.deactivatedAt, required this.version, required this.createdAt, required this.createdByName, required this.updatedAt, required this.updatedByName, this.phone}): _trades = trades;
  factory _TierResponse.fromJson(Map<String, dynamic> json) => _$TierResponseFromJson(json);

@override final  String id;
@override final  String fullName;
@override final  String? address;
@override final  String? wilaya;
@override final  String? commune;
@override final  String? note;
/// Métiers de la personne (au moins un).
 final  List<TierTradeResponse> _trades;
/// Métiers de la personne (au moins un).
@override List<TierTradeResponse> get trades {
  if (_trades is EqualUnmodifiableListView) return _trades;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_trades);
}

@override final  bool isActive;
@override final  DateTime? deactivatedAt;
@override final  String version;
@override final  DateTime createdAt;
@override final  String? createdByName;
@override final  DateTime? updatedAt;
@override final  String? updatedByName;
/// Téléphone au format algérien ; donnée personnelle.
@override final  String? phone;

/// Create a copy of TierResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TierResponseCopyWith<_TierResponse> get copyWith => __$TierResponseCopyWithImpl<_TierResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TierResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _TierResponse&&(identical(other.id, id) || other.id == id)&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.address, address) || other.address == address)&&(identical(other.wilaya, wilaya) || other.wilaya == wilaya)&&(identical(other.commune, commune) || other.commune == commune)&&(identical(other.note, note) || other.note == note)&&const DeepCollectionEquality().equals(other._trades, _trades)&&(identical(other.isActive, isActive) || other.isActive == isActive)&&(identical(other.deactivatedAt, deactivatedAt) || other.deactivatedAt == deactivatedAt)&&(identical(other.version, version) || other.version == version)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.createdByName, createdByName) || other.createdByName == createdByName)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.updatedByName, updatedByName) || other.updatedByName == updatedByName)&&(identical(other.phone, phone) || other.phone == phone));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,fullName,address,wilaya,commune,note,const DeepCollectionEquality().hash(_trades),isActive,deactivatedAt,version,createdAt,createdByName,updatedAt,updatedByName,phone);

@override
String toString() {
  return 'TierResponse(id: $id, fullName: $fullName, address: $address, wilaya: $wilaya, commune: $commune, note: $note, trades: $trades, isActive: $isActive, deactivatedAt: $deactivatedAt, version: $version, createdAt: $createdAt, createdByName: $createdByName, updatedAt: $updatedAt, updatedByName: $updatedByName, phone: $phone)';
}


}

/// @nodoc
abstract mixin class _$TierResponseCopyWith<$Res> implements $TierResponseCopyWith<$Res> {
  factory _$TierResponseCopyWith(_TierResponse value, $Res Function(_TierResponse) _then) = __$TierResponseCopyWithImpl;
@override @useResult
$Res call({
 String id, String fullName, String? address, String? wilaya, String? commune, String? note, List<TierTradeResponse> trades, bool isActive, DateTime? deactivatedAt, String version, DateTime createdAt, String? createdByName, DateTime? updatedAt, String? updatedByName, String? phone
});



}
/// @nodoc
class __$TierResponseCopyWithImpl<$Res>
    implements _$TierResponseCopyWith<$Res> {
  __$TierResponseCopyWithImpl(this._self, this._then);

  final _TierResponse _self;
  final $Res Function(_TierResponse) _then;

/// Create a copy of TierResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? fullName = null,Object? address = freezed,Object? wilaya = freezed,Object? commune = freezed,Object? note = freezed,Object? trades = null,Object? isActive = null,Object? deactivatedAt = freezed,Object? version = null,Object? createdAt = null,Object? createdByName = freezed,Object? updatedAt = freezed,Object? updatedByName = freezed,Object? phone = freezed,}) {
  return _then(_TierResponse(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,address: freezed == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String?,wilaya: freezed == wilaya ? _self.wilaya : wilaya // ignore: cast_nullable_to_non_nullable
as String?,commune: freezed == commune ? _self.commune : commune // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,trades: null == trades ? _self._trades : trades // ignore: cast_nullable_to_non_nullable
as List<TierTradeResponse>,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,deactivatedAt: freezed == deactivatedAt ? _self.deactivatedAt : deactivatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,createdByName: freezed == createdByName ? _self.createdByName : createdByName // ignore: cast_nullable_to_non_nullable
as String?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedByName: freezed == updatedByName ? _self.updatedByName : updatedByName // ignore: cast_nullable_to_non_nullable
as String?,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
