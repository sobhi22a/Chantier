// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'trade_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$TradeResponse {

 String get id; String get nameFr; String? get nameAr; bool get isActive; String get version;
/// Create a copy of TradeResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TradeResponseCopyWith<TradeResponse> get copyWith => _$TradeResponseCopyWithImpl<TradeResponse>(this as TradeResponse, _$identity);

  /// Serializes this TradeResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TradeResponse&&(identical(other.id, id) || other.id == id)&&(identical(other.nameFr, nameFr) || other.nameFr == nameFr)&&(identical(other.nameAr, nameAr) || other.nameAr == nameAr)&&(identical(other.isActive, isActive) || other.isActive == isActive)&&(identical(other.version, version) || other.version == version));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,nameFr,nameAr,isActive,version);

@override
String toString() {
  return 'TradeResponse(id: $id, nameFr: $nameFr, nameAr: $nameAr, isActive: $isActive, version: $version)';
}


}

/// @nodoc
abstract mixin class $TradeResponseCopyWith<$Res>  {
  factory $TradeResponseCopyWith(TradeResponse value, $Res Function(TradeResponse) _then) = _$TradeResponseCopyWithImpl;
@useResult
$Res call({
 String id, String nameFr, String? nameAr, bool isActive, String version
});



}
/// @nodoc
class _$TradeResponseCopyWithImpl<$Res>
    implements $TradeResponseCopyWith<$Res> {
  _$TradeResponseCopyWithImpl(this._self, this._then);

  final TradeResponse _self;
  final $Res Function(TradeResponse) _then;

/// Create a copy of TradeResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? nameFr = null,Object? nameAr = freezed,Object? isActive = null,Object? version = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,nameFr: null == nameFr ? _self.nameFr : nameFr // ignore: cast_nullable_to_non_nullable
as String,nameAr: freezed == nameAr ? _self.nameAr : nameAr // ignore: cast_nullable_to_non_nullable
as String?,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _TradeResponse implements TradeResponse {
  const _TradeResponse({required this.id, required this.nameFr, required this.nameAr, required this.isActive, required this.version});
  factory _TradeResponse.fromJson(Map<String, dynamic> json) => _$TradeResponseFromJson(json);

@override final  String id;
@override final  String nameFr;
@override final  String? nameAr;
@override final  bool isActive;
@override final  String version;

/// Create a copy of TradeResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TradeResponseCopyWith<_TradeResponse> get copyWith => __$TradeResponseCopyWithImpl<_TradeResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TradeResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _TradeResponse&&(identical(other.id, id) || other.id == id)&&(identical(other.nameFr, nameFr) || other.nameFr == nameFr)&&(identical(other.nameAr, nameAr) || other.nameAr == nameAr)&&(identical(other.isActive, isActive) || other.isActive == isActive)&&(identical(other.version, version) || other.version == version));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,nameFr,nameAr,isActive,version);

@override
String toString() {
  return 'TradeResponse(id: $id, nameFr: $nameFr, nameAr: $nameAr, isActive: $isActive, version: $version)';
}


}

/// @nodoc
abstract mixin class _$TradeResponseCopyWith<$Res> implements $TradeResponseCopyWith<$Res> {
  factory _$TradeResponseCopyWith(_TradeResponse value, $Res Function(_TradeResponse) _then) = __$TradeResponseCopyWithImpl;
@override @useResult
$Res call({
 String id, String nameFr, String? nameAr, bool isActive, String version
});



}
/// @nodoc
class __$TradeResponseCopyWithImpl<$Res>
    implements _$TradeResponseCopyWith<$Res> {
  __$TradeResponseCopyWithImpl(this._self, this._then);

  final _TradeResponse _self;
  final $Res Function(_TradeResponse) _then;

/// Create a copy of TradeResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? nameFr = null,Object? nameAr = freezed,Object? isActive = null,Object? version = null,}) {
  return _then(_TradeResponse(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,nameFr: null == nameFr ? _self.nameFr : nameFr // ignore: cast_nullable_to_non_nullable
as String,nameAr: freezed == nameAr ? _self.nameAr : nameAr // ignore: cast_nullable_to_non_nullable
as String?,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
