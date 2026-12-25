// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'update_cash_category_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$UpdateCashCategoryRequest {

/// Version lue avec la catégorie ; une version périmée donne 409 `CONFLIT_VERSION`.
 String get version;/// Nom en français.
 String get nameFr;/// Nom en arabe (facultatif).
 String? get nameAr;/// La personne payée se choisit dans la liste des personnes du chantier.
 bool? get requiresPerson;/// Une remarque est obligatoire.
 bool? get requiresNote;/// Rang d'affichage ; absent : à la suite des autres (création) ou inchangé (modification).
 int? get sortOrder;
/// Create a copy of UpdateCashCategoryRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UpdateCashCategoryRequestCopyWith<UpdateCashCategoryRequest> get copyWith => _$UpdateCashCategoryRequestCopyWithImpl<UpdateCashCategoryRequest>(this as UpdateCashCategoryRequest, _$identity);

  /// Serializes this UpdateCashCategoryRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UpdateCashCategoryRequest&&(identical(other.version, version) || other.version == version)&&(identical(other.nameFr, nameFr) || other.nameFr == nameFr)&&(identical(other.nameAr, nameAr) || other.nameAr == nameAr)&&(identical(other.requiresPerson, requiresPerson) || other.requiresPerson == requiresPerson)&&(identical(other.requiresNote, requiresNote) || other.requiresNote == requiresNote)&&(identical(other.sortOrder, sortOrder) || other.sortOrder == sortOrder));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,version,nameFr,nameAr,requiresPerson,requiresNote,sortOrder);

@override
String toString() {
  return 'UpdateCashCategoryRequest(version: $version, nameFr: $nameFr, nameAr: $nameAr, requiresPerson: $requiresPerson, requiresNote: $requiresNote, sortOrder: $sortOrder)';
}


}

/// @nodoc
abstract mixin class $UpdateCashCategoryRequestCopyWith<$Res>  {
  factory $UpdateCashCategoryRequestCopyWith(UpdateCashCategoryRequest value, $Res Function(UpdateCashCategoryRequest) _then) = _$UpdateCashCategoryRequestCopyWithImpl;
@useResult
$Res call({
 String version, String nameFr, String? nameAr, bool? requiresPerson, bool? requiresNote, int? sortOrder
});



}
/// @nodoc
class _$UpdateCashCategoryRequestCopyWithImpl<$Res>
    implements $UpdateCashCategoryRequestCopyWith<$Res> {
  _$UpdateCashCategoryRequestCopyWithImpl(this._self, this._then);

  final UpdateCashCategoryRequest _self;
  final $Res Function(UpdateCashCategoryRequest) _then;

/// Create a copy of UpdateCashCategoryRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? version = null,Object? nameFr = null,Object? nameAr = freezed,Object? requiresPerson = freezed,Object? requiresNote = freezed,Object? sortOrder = freezed,}) {
  return _then(_self.copyWith(
version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,nameFr: null == nameFr ? _self.nameFr : nameFr // ignore: cast_nullable_to_non_nullable
as String,nameAr: freezed == nameAr ? _self.nameAr : nameAr // ignore: cast_nullable_to_non_nullable
as String?,requiresPerson: freezed == requiresPerson ? _self.requiresPerson : requiresPerson // ignore: cast_nullable_to_non_nullable
as bool?,requiresNote: freezed == requiresNote ? _self.requiresNote : requiresNote // ignore: cast_nullable_to_non_nullable
as bool?,sortOrder: freezed == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _UpdateCashCategoryRequest implements UpdateCashCategoryRequest {
  const _UpdateCashCategoryRequest({required this.version, required this.nameFr, this.nameAr, this.requiresPerson, this.requiresNote, this.sortOrder});
  factory _UpdateCashCategoryRequest.fromJson(Map<String, dynamic> json) => _$UpdateCashCategoryRequestFromJson(json);

/// Version lue avec la catégorie ; une version périmée donne 409 `CONFLIT_VERSION`.
@override final  String version;
/// Nom en français.
@override final  String nameFr;
/// Nom en arabe (facultatif).
@override final  String? nameAr;
/// La personne payée se choisit dans la liste des personnes du chantier.
@override final  bool? requiresPerson;
/// Une remarque est obligatoire.
@override final  bool? requiresNote;
/// Rang d'affichage ; absent : à la suite des autres (création) ou inchangé (modification).
@override final  int? sortOrder;

/// Create a copy of UpdateCashCategoryRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UpdateCashCategoryRequestCopyWith<_UpdateCashCategoryRequest> get copyWith => __$UpdateCashCategoryRequestCopyWithImpl<_UpdateCashCategoryRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UpdateCashCategoryRequestToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _UpdateCashCategoryRequest&&(identical(other.version, version) || other.version == version)&&(identical(other.nameFr, nameFr) || other.nameFr == nameFr)&&(identical(other.nameAr, nameAr) || other.nameAr == nameAr)&&(identical(other.requiresPerson, requiresPerson) || other.requiresPerson == requiresPerson)&&(identical(other.requiresNote, requiresNote) || other.requiresNote == requiresNote)&&(identical(other.sortOrder, sortOrder) || other.sortOrder == sortOrder));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,version,nameFr,nameAr,requiresPerson,requiresNote,sortOrder);

@override
String toString() {
  return 'UpdateCashCategoryRequest(version: $version, nameFr: $nameFr, nameAr: $nameAr, requiresPerson: $requiresPerson, requiresNote: $requiresNote, sortOrder: $sortOrder)';
}


}

/// @nodoc
abstract mixin class _$UpdateCashCategoryRequestCopyWith<$Res> implements $UpdateCashCategoryRequestCopyWith<$Res> {
  factory _$UpdateCashCategoryRequestCopyWith(_UpdateCashCategoryRequest value, $Res Function(_UpdateCashCategoryRequest) _then) = __$UpdateCashCategoryRequestCopyWithImpl;
@override @useResult
$Res call({
 String version, String nameFr, String? nameAr, bool? requiresPerson, bool? requiresNote, int? sortOrder
});



}
/// @nodoc
class __$UpdateCashCategoryRequestCopyWithImpl<$Res>
    implements _$UpdateCashCategoryRequestCopyWith<$Res> {
  __$UpdateCashCategoryRequestCopyWithImpl(this._self, this._then);

  final _UpdateCashCategoryRequest _self;
  final $Res Function(_UpdateCashCategoryRequest) _then;

/// Create a copy of UpdateCashCategoryRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? version = null,Object? nameFr = null,Object? nameAr = freezed,Object? requiresPerson = freezed,Object? requiresNote = freezed,Object? sortOrder = freezed,}) {
  return _then(_UpdateCashCategoryRequest(
version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,nameFr: null == nameFr ? _self.nameFr : nameFr // ignore: cast_nullable_to_non_nullable
as String,nameAr: freezed == nameAr ? _self.nameAr : nameAr // ignore: cast_nullable_to_non_nullable
as String?,requiresPerson: freezed == requiresPerson ? _self.requiresPerson : requiresPerson // ignore: cast_nullable_to_non_nullable
as bool?,requiresNote: freezed == requiresNote ? _self.requiresNote : requiresNote // ignore: cast_nullable_to_non_nullable
as bool?,sortOrder: freezed == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

// dart format on
