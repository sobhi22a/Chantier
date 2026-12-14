// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'zone_level_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ZoneLevelRequest {

/// Type de local de ce niveau (Floor, Apartment, Bedroom, ou un type du catalogue).
 String get roomType;/// Nombre de zones créées dans chaque zone du niveau précédent (1 à 200).
 int? get count;/// Numéro de la première zone (1 par défaut).
 int? get startNumber;/// Superficie en m² de chaque zone du niveau (facultative), 2 décimales au maximum.
 double? get area;/// Cote en mètres de la première zone ; sans elle, les zones reprennent la cote de leur parent.
 double? get elevationStart;/// Écart de cote entre deux zones successives (hauteur d'étage), en mètres. Le serveur fait le calcul.
 double? get elevationStep;/// Vrai : ce niveau est créé au même niveau que le précédent, dans les mêmes zones parentes (par exemple un couloir à côté des.
/// chambres d'un appartement). Faux (défaut) : il est créé à l'intérieur de chaque zone du niveau précédent. Interdit sur le premier niveau.
 bool? get sameLevelAsPrevious;
/// Create a copy of ZoneLevelRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ZoneLevelRequestCopyWith<ZoneLevelRequest> get copyWith => _$ZoneLevelRequestCopyWithImpl<ZoneLevelRequest>(this as ZoneLevelRequest, _$identity);

  /// Serializes this ZoneLevelRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ZoneLevelRequest&&(identical(other.roomType, roomType) || other.roomType == roomType)&&(identical(other.count, count) || other.count == count)&&(identical(other.startNumber, startNumber) || other.startNumber == startNumber)&&(identical(other.area, area) || other.area == area)&&(identical(other.elevationStart, elevationStart) || other.elevationStart == elevationStart)&&(identical(other.elevationStep, elevationStep) || other.elevationStep == elevationStep)&&(identical(other.sameLevelAsPrevious, sameLevelAsPrevious) || other.sameLevelAsPrevious == sameLevelAsPrevious));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,roomType,count,startNumber,area,elevationStart,elevationStep,sameLevelAsPrevious);

@override
String toString() {
  return 'ZoneLevelRequest(roomType: $roomType, count: $count, startNumber: $startNumber, area: $area, elevationStart: $elevationStart, elevationStep: $elevationStep, sameLevelAsPrevious: $sameLevelAsPrevious)';
}


}

/// @nodoc
abstract mixin class $ZoneLevelRequestCopyWith<$Res>  {
  factory $ZoneLevelRequestCopyWith(ZoneLevelRequest value, $Res Function(ZoneLevelRequest) _then) = _$ZoneLevelRequestCopyWithImpl;
@useResult
$Res call({
 String roomType, int? count, int? startNumber, double? area, double? elevationStart, double? elevationStep, bool? sameLevelAsPrevious
});



}
/// @nodoc
class _$ZoneLevelRequestCopyWithImpl<$Res>
    implements $ZoneLevelRequestCopyWith<$Res> {
  _$ZoneLevelRequestCopyWithImpl(this._self, this._then);

  final ZoneLevelRequest _self;
  final $Res Function(ZoneLevelRequest) _then;

/// Create a copy of ZoneLevelRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? roomType = null,Object? count = freezed,Object? startNumber = freezed,Object? area = freezed,Object? elevationStart = freezed,Object? elevationStep = freezed,Object? sameLevelAsPrevious = freezed,}) {
  return _then(_self.copyWith(
roomType: null == roomType ? _self.roomType : roomType // ignore: cast_nullable_to_non_nullable
as String,count: freezed == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int?,startNumber: freezed == startNumber ? _self.startNumber : startNumber // ignore: cast_nullable_to_non_nullable
as int?,area: freezed == area ? _self.area : area // ignore: cast_nullable_to_non_nullable
as double?,elevationStart: freezed == elevationStart ? _self.elevationStart : elevationStart // ignore: cast_nullable_to_non_nullable
as double?,elevationStep: freezed == elevationStep ? _self.elevationStep : elevationStep // ignore: cast_nullable_to_non_nullable
as double?,sameLevelAsPrevious: freezed == sameLevelAsPrevious ? _self.sameLevelAsPrevious : sameLevelAsPrevious // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _ZoneLevelRequest implements ZoneLevelRequest {
  const _ZoneLevelRequest({required this.roomType, this.count, this.startNumber, this.area, this.elevationStart, this.elevationStep, this.sameLevelAsPrevious});
  factory _ZoneLevelRequest.fromJson(Map<String, dynamic> json) => _$ZoneLevelRequestFromJson(json);

/// Type de local de ce niveau (Floor, Apartment, Bedroom, ou un type du catalogue).
@override final  String roomType;
/// Nombre de zones créées dans chaque zone du niveau précédent (1 à 200).
@override final  int? count;
/// Numéro de la première zone (1 par défaut).
@override final  int? startNumber;
/// Superficie en m² de chaque zone du niveau (facultative), 2 décimales au maximum.
@override final  double? area;
/// Cote en mètres de la première zone ; sans elle, les zones reprennent la cote de leur parent.
@override final  double? elevationStart;
/// Écart de cote entre deux zones successives (hauteur d'étage), en mètres. Le serveur fait le calcul.
@override final  double? elevationStep;
/// Vrai : ce niveau est créé au même niveau que le précédent, dans les mêmes zones parentes (par exemple un couloir à côté des.
/// chambres d'un appartement). Faux (défaut) : il est créé à l'intérieur de chaque zone du niveau précédent. Interdit sur le premier niveau.
@override final  bool? sameLevelAsPrevious;

/// Create a copy of ZoneLevelRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ZoneLevelRequestCopyWith<_ZoneLevelRequest> get copyWith => __$ZoneLevelRequestCopyWithImpl<_ZoneLevelRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ZoneLevelRequestToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ZoneLevelRequest&&(identical(other.roomType, roomType) || other.roomType == roomType)&&(identical(other.count, count) || other.count == count)&&(identical(other.startNumber, startNumber) || other.startNumber == startNumber)&&(identical(other.area, area) || other.area == area)&&(identical(other.elevationStart, elevationStart) || other.elevationStart == elevationStart)&&(identical(other.elevationStep, elevationStep) || other.elevationStep == elevationStep)&&(identical(other.sameLevelAsPrevious, sameLevelAsPrevious) || other.sameLevelAsPrevious == sameLevelAsPrevious));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,roomType,count,startNumber,area,elevationStart,elevationStep,sameLevelAsPrevious);

@override
String toString() {
  return 'ZoneLevelRequest(roomType: $roomType, count: $count, startNumber: $startNumber, area: $area, elevationStart: $elevationStart, elevationStep: $elevationStep, sameLevelAsPrevious: $sameLevelAsPrevious)';
}


}

/// @nodoc
abstract mixin class _$ZoneLevelRequestCopyWith<$Res> implements $ZoneLevelRequestCopyWith<$Res> {
  factory _$ZoneLevelRequestCopyWith(_ZoneLevelRequest value, $Res Function(_ZoneLevelRequest) _then) = __$ZoneLevelRequestCopyWithImpl;
@override @useResult
$Res call({
 String roomType, int? count, int? startNumber, double? area, double? elevationStart, double? elevationStep, bool? sameLevelAsPrevious
});



}
/// @nodoc
class __$ZoneLevelRequestCopyWithImpl<$Res>
    implements _$ZoneLevelRequestCopyWith<$Res> {
  __$ZoneLevelRequestCopyWithImpl(this._self, this._then);

  final _ZoneLevelRequest _self;
  final $Res Function(_ZoneLevelRequest) _then;

/// Create a copy of ZoneLevelRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? roomType = null,Object? count = freezed,Object? startNumber = freezed,Object? area = freezed,Object? elevationStart = freezed,Object? elevationStep = freezed,Object? sameLevelAsPrevious = freezed,}) {
  return _then(_ZoneLevelRequest(
roomType: null == roomType ? _self.roomType : roomType // ignore: cast_nullable_to_non_nullable
as String,count: freezed == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int?,startNumber: freezed == startNumber ? _self.startNumber : startNumber // ignore: cast_nullable_to_non_nullable
as int?,area: freezed == area ? _self.area : area // ignore: cast_nullable_to_non_nullable
as double?,elevationStart: freezed == elevationStart ? _self.elevationStart : elevationStart // ignore: cast_nullable_to_non_nullable
as double?,elevationStep: freezed == elevationStep ? _self.elevationStep : elevationStep // ignore: cast_nullable_to_non_nullable
as double?,sameLevelAsPrevious: freezed == sameLevelAsPrevious ? _self.sameLevelAsPrevious : sameLevelAsPrevious // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}


}

// dart format on
