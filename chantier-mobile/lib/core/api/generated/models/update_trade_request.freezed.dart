// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'update_trade_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$UpdateTradeRequest {

/// Version lue avec le métier ; une version périmée donne 409 `CONFLIT_VERSION`.
 String get version;/// Nom en français (obligatoire, unique sans tenir compte de la casse, des accents ni des espaces superflus).
 String get nameFr;/// Nom en arabe (facultatif).
 String? get nameAr;
/// Create a copy of UpdateTradeRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UpdateTradeRequestCopyWith<UpdateTradeRequest> get copyWith => _$UpdateTradeRequestCopyWithImpl<UpdateTradeRequest>(this as UpdateTradeRequest, _$identity);

  /// Serializes this UpdateTradeRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UpdateTradeRequest&&(identical(other.version, version) || other.version == version)&&(identical(other.nameFr, nameFr) || other.nameFr == nameFr)&&(identical(other.nameAr, nameAr) || other.nameAr == nameAr));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,version,nameFr,nameAr);

@override
String toString() {
  return 'UpdateTradeRequest(version: $version, nameFr: $nameFr, nameAr: $nameAr)';
}


}

/// @nodoc
abstract mixin class $UpdateTradeRequestCopyWith<$Res>  {
  factory $UpdateTradeRequestCopyWith(UpdateTradeRequest value, $Res Function(UpdateTradeRequest) _then) = _$UpdateTradeRequestCopyWithImpl;
@useResult
$Res call({
 String version, String nameFr, String? nameAr
});



}
/// @nodoc
class _$UpdateTradeRequestCopyWithImpl<$Res>
    implements $UpdateTradeRequestCopyWith<$Res> {
  _$UpdateTradeRequestCopyWithImpl(this._self, this._then);

  final UpdateTradeRequest _self;
  final $Res Function(UpdateTradeRequest) _then;

/// Create a copy of UpdateTradeRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? version = null,Object? nameFr = null,Object? nameAr = freezed,}) {
  return _then(_self.copyWith(
version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,nameFr: null == nameFr ? _self.nameFr : nameFr // ignore: cast_nullable_to_non_nullable
as String,nameAr: freezed == nameAr ? _self.nameAr : nameAr // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _UpdateTradeRequest implements UpdateTradeRequest {
  const _UpdateTradeRequest({required this.version, required this.nameFr, this.nameAr});
  factory _UpdateTradeRequest.fromJson(Map<String, dynamic> json) => _$UpdateTradeRequestFromJson(json);

/// Version lue avec le métier ; une version périmée donne 409 `CONFLIT_VERSION`.
@override final  String version;
/// Nom en français (obligatoire, unique sans tenir compte de la casse, des accents ni des espaces superflus).
@override final  String nameFr;
/// Nom en arabe (facultatif).
@override final  String? nameAr;

/// Create a copy of UpdateTradeRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UpdateTradeRequestCopyWith<_UpdateTradeRequest> get copyWith => __$UpdateTradeRequestCopyWithImpl<_UpdateTradeRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UpdateTradeRequestToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _UpdateTradeRequest&&(identical(other.version, version) || other.version == version)&&(identical(other.nameFr, nameFr) || other.nameFr == nameFr)&&(identical(other.nameAr, nameAr) || other.nameAr == nameAr));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,version,nameFr,nameAr);

@override
String toString() {
  return 'UpdateTradeRequest(version: $version, nameFr: $nameFr, nameAr: $nameAr)';
}


}

/// @nodoc
abstract mixin class _$UpdateTradeRequestCopyWith<$Res> implements $UpdateTradeRequestCopyWith<$Res> {
  factory _$UpdateTradeRequestCopyWith(_UpdateTradeRequest value, $Res Function(_UpdateTradeRequest) _then) = __$UpdateTradeRequestCopyWithImpl;
@override @useResult
$Res call({
 String version, String nameFr, String? nameAr
});



}
/// @nodoc
class __$UpdateTradeRequestCopyWithImpl<$Res>
    implements _$UpdateTradeRequestCopyWith<$Res> {
  __$UpdateTradeRequestCopyWithImpl(this._self, this._then);

  final _UpdateTradeRequest _self;
  final $Res Function(_UpdateTradeRequest) _then;

/// Create a copy of UpdateTradeRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? version = null,Object? nameFr = null,Object? nameAr = freezed,}) {
  return _then(_UpdateTradeRequest(
version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,nameFr: null == nameFr ? _self.nameFr : nameFr // ignore: cast_nullable_to_non_nullable
as String,nameAr: freezed == nameAr ? _self.nameAr : nameAr // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
