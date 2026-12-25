// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'create_cash_category_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CreateCashCategoryRequest {

/// Nom en français.
 String get nameFr;/// Nom en arabe (facultatif).
 String? get nameAr;/// La personne payée se choisit dans la liste des personnes du chantier.
 bool? get requiresPerson;/// Une remarque est obligatoire.
 bool? get requiresNote;/// Rang d'affichage ; absent : à la suite des autres (création) ou inchangé (modification).
 int? get sortOrder;
/// Create a copy of CreateCashCategoryRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CreateCashCategoryRequestCopyWith<CreateCashCategoryRequest> get copyWith => _$CreateCashCategoryRequestCopyWithImpl<CreateCashCategoryRequest>(this as CreateCashCategoryRequest, _$identity);

  /// Serializes this CreateCashCategoryRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CreateCashCategoryRequest&&(identical(other.nameFr, nameFr) || other.nameFr == nameFr)&&(identical(other.nameAr, nameAr) || other.nameAr == nameAr)&&(identical(other.requiresPerson, requiresPerson) || other.requiresPerson == requiresPerson)&&(identical(other.requiresNote, requiresNote) || other.requiresNote == requiresNote)&&(identical(other.sortOrder, sortOrder) || other.sortOrder == sortOrder));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,nameFr,nameAr,requiresPerson,requiresNote,sortOrder);

@override
String toString() {
  return 'CreateCashCategoryRequest(nameFr: $nameFr, nameAr: $nameAr, requiresPerson: $requiresPerson, requiresNote: $requiresNote, sortOrder: $sortOrder)';
}


}

/// @nodoc
abstract mixin class $CreateCashCategoryRequestCopyWith<$Res>  {
  factory $CreateCashCategoryRequestCopyWith(CreateCashCategoryRequest value, $Res Function(CreateCashCategoryRequest) _then) = _$CreateCashCategoryRequestCopyWithImpl;
@useResult
$Res call({
 String nameFr, String? nameAr, bool? requiresPerson, bool? requiresNote, int? sortOrder
});



}
/// @nodoc
class _$CreateCashCategoryRequestCopyWithImpl<$Res>
    implements $CreateCashCategoryRequestCopyWith<$Res> {
  _$CreateCashCategoryRequestCopyWithImpl(this._self, this._then);

  final CreateCashCategoryRequest _self;
  final $Res Function(CreateCashCategoryRequest) _then;

/// Create a copy of CreateCashCategoryRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? nameFr = null,Object? nameAr = freezed,Object? requiresPerson = freezed,Object? requiresNote = freezed,Object? sortOrder = freezed,}) {
  return _then(_self.copyWith(
nameFr: null == nameFr ? _self.nameFr : nameFr // ignore: cast_nullable_to_non_nullable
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

class _CreateCashCategoryRequest implements CreateCashCategoryRequest {
  const _CreateCashCategoryRequest({required this.nameFr, this.nameAr, this.requiresPerson, this.requiresNote, this.sortOrder});
  factory _CreateCashCategoryRequest.fromJson(Map<String, dynamic> json) => _$CreateCashCategoryRequestFromJson(json);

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

/// Create a copy of CreateCashCategoryRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CreateCashCategoryRequestCopyWith<_CreateCashCategoryRequest> get copyWith => __$CreateCashCategoryRequestCopyWithImpl<_CreateCashCategoryRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CreateCashCategoryRequestToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CreateCashCategoryRequest&&(identical(other.nameFr, nameFr) || other.nameFr == nameFr)&&(identical(other.nameAr, nameAr) || other.nameAr == nameAr)&&(identical(other.requiresPerson, requiresPerson) || other.requiresPerson == requiresPerson)&&(identical(other.requiresNote, requiresNote) || other.requiresNote == requiresNote)&&(identical(other.sortOrder, sortOrder) || other.sortOrder == sortOrder));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,nameFr,nameAr,requiresPerson,requiresNote,sortOrder);

@override
String toString() {
  return 'CreateCashCategoryRequest(nameFr: $nameFr, nameAr: $nameAr, requiresPerson: $requiresPerson, requiresNote: $requiresNote, sortOrder: $sortOrder)';
}


}

/// @nodoc
abstract mixin class _$CreateCashCategoryRequestCopyWith<$Res> implements $CreateCashCategoryRequestCopyWith<$Res> {
  factory _$CreateCashCategoryRequestCopyWith(_CreateCashCategoryRequest value, $Res Function(_CreateCashCategoryRequest) _then) = __$CreateCashCategoryRequestCopyWithImpl;
@override @useResult
$Res call({
 String nameFr, String? nameAr, bool? requiresPerson, bool? requiresNote, int? sortOrder
});



}
/// @nodoc
class __$CreateCashCategoryRequestCopyWithImpl<$Res>
    implements _$CreateCashCategoryRequestCopyWith<$Res> {
  __$CreateCashCategoryRequestCopyWithImpl(this._self, this._then);

  final _CreateCashCategoryRequest _self;
  final $Res Function(_CreateCashCategoryRequest) _then;

/// Create a copy of CreateCashCategoryRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? nameFr = null,Object? nameAr = freezed,Object? requiresPerson = freezed,Object? requiresNote = freezed,Object? sortOrder = freezed,}) {
  return _then(_CreateCashCategoryRequest(
nameFr: null == nameFr ? _self.nameFr : nameFr // ignore: cast_nullable_to_non_nullable
as String,nameAr: freezed == nameAr ? _self.nameAr : nameAr // ignore: cast_nullable_to_non_nullable
as String?,requiresPerson: freezed == requiresPerson ? _self.requiresPerson : requiresPerson // ignore: cast_nullable_to_non_nullable
as bool?,requiresNote: freezed == requiresNote ? _self.requiresNote : requiresNote // ignore: cast_nullable_to_non_nullable
as bool?,sortOrder: freezed == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

// dart format on
