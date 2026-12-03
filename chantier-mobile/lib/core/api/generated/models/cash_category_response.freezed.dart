// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'cash_category_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CashCategoryResponse {

 String get id; String get nameFr; String? get nameAr; bool get requiresPerson; bool get requiresNote; String? get systemCode; int get sortOrder; bool get isActive; String get version;
/// Create a copy of CashCategoryResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CashCategoryResponseCopyWith<CashCategoryResponse> get copyWith => _$CashCategoryResponseCopyWithImpl<CashCategoryResponse>(this as CashCategoryResponse, _$identity);

  /// Serializes this CashCategoryResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CashCategoryResponse&&(identical(other.id, id) || other.id == id)&&(identical(other.nameFr, nameFr) || other.nameFr == nameFr)&&(identical(other.nameAr, nameAr) || other.nameAr == nameAr)&&(identical(other.requiresPerson, requiresPerson) || other.requiresPerson == requiresPerson)&&(identical(other.requiresNote, requiresNote) || other.requiresNote == requiresNote)&&(identical(other.systemCode, systemCode) || other.systemCode == systemCode)&&(identical(other.sortOrder, sortOrder) || other.sortOrder == sortOrder)&&(identical(other.isActive, isActive) || other.isActive == isActive)&&(identical(other.version, version) || other.version == version));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,nameFr,nameAr,requiresPerson,requiresNote,systemCode,sortOrder,isActive,version);

@override
String toString() {
  return 'CashCategoryResponse(id: $id, nameFr: $nameFr, nameAr: $nameAr, requiresPerson: $requiresPerson, requiresNote: $requiresNote, systemCode: $systemCode, sortOrder: $sortOrder, isActive: $isActive, version: $version)';
}


}

/// @nodoc
abstract mixin class $CashCategoryResponseCopyWith<$Res>  {
  factory $CashCategoryResponseCopyWith(CashCategoryResponse value, $Res Function(CashCategoryResponse) _then) = _$CashCategoryResponseCopyWithImpl;
@useResult
$Res call({
 String id, String nameFr, String? nameAr, bool requiresPerson, bool requiresNote, String? systemCode, int sortOrder, bool isActive, String version
});



}
/// @nodoc
class _$CashCategoryResponseCopyWithImpl<$Res>
    implements $CashCategoryResponseCopyWith<$Res> {
  _$CashCategoryResponseCopyWithImpl(this._self, this._then);

  final CashCategoryResponse _self;
  final $Res Function(CashCategoryResponse) _then;

/// Create a copy of CashCategoryResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? nameFr = null,Object? nameAr = freezed,Object? requiresPerson = null,Object? requiresNote = null,Object? systemCode = freezed,Object? sortOrder = null,Object? isActive = null,Object? version = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,nameFr: null == nameFr ? _self.nameFr : nameFr // ignore: cast_nullable_to_non_nullable
as String,nameAr: freezed == nameAr ? _self.nameAr : nameAr // ignore: cast_nullable_to_non_nullable
as String?,requiresPerson: null == requiresPerson ? _self.requiresPerson : requiresPerson // ignore: cast_nullable_to_non_nullable
as bool,requiresNote: null == requiresNote ? _self.requiresNote : requiresNote // ignore: cast_nullable_to_non_nullable
as bool,systemCode: freezed == systemCode ? _self.systemCode : systemCode // ignore: cast_nullable_to_non_nullable
as String?,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _CashCategoryResponse implements CashCategoryResponse {
  const _CashCategoryResponse({required this.id, required this.nameFr, required this.nameAr, required this.requiresPerson, required this.requiresNote, required this.systemCode, required this.sortOrder, required this.isActive, required this.version});
  factory _CashCategoryResponse.fromJson(Map<String, dynamic> json) => _$CashCategoryResponseFromJson(json);

@override final  String id;
@override final  String nameFr;
@override final  String? nameAr;
@override final  bool requiresPerson;
@override final  bool requiresNote;
@override final  String? systemCode;
@override final  int sortOrder;
@override final  bool isActive;
@override final  String version;

/// Create a copy of CashCategoryResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CashCategoryResponseCopyWith<_CashCategoryResponse> get copyWith => __$CashCategoryResponseCopyWithImpl<_CashCategoryResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CashCategoryResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CashCategoryResponse&&(identical(other.id, id) || other.id == id)&&(identical(other.nameFr, nameFr) || other.nameFr == nameFr)&&(identical(other.nameAr, nameAr) || other.nameAr == nameAr)&&(identical(other.requiresPerson, requiresPerson) || other.requiresPerson == requiresPerson)&&(identical(other.requiresNote, requiresNote) || other.requiresNote == requiresNote)&&(identical(other.systemCode, systemCode) || other.systemCode == systemCode)&&(identical(other.sortOrder, sortOrder) || other.sortOrder == sortOrder)&&(identical(other.isActive, isActive) || other.isActive == isActive)&&(identical(other.version, version) || other.version == version));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,nameFr,nameAr,requiresPerson,requiresNote,systemCode,sortOrder,isActive,version);

@override
String toString() {
  return 'CashCategoryResponse(id: $id, nameFr: $nameFr, nameAr: $nameAr, requiresPerson: $requiresPerson, requiresNote: $requiresNote, systemCode: $systemCode, sortOrder: $sortOrder, isActive: $isActive, version: $version)';
}


}

/// @nodoc
abstract mixin class _$CashCategoryResponseCopyWith<$Res> implements $CashCategoryResponseCopyWith<$Res> {
  factory _$CashCategoryResponseCopyWith(_CashCategoryResponse value, $Res Function(_CashCategoryResponse) _then) = __$CashCategoryResponseCopyWithImpl;
@override @useResult
$Res call({
 String id, String nameFr, String? nameAr, bool requiresPerson, bool requiresNote, String? systemCode, int sortOrder, bool isActive, String version
});



}
/// @nodoc
class __$CashCategoryResponseCopyWithImpl<$Res>
    implements _$CashCategoryResponseCopyWith<$Res> {
  __$CashCategoryResponseCopyWithImpl(this._self, this._then);

  final _CashCategoryResponse _self;
  final $Res Function(_CashCategoryResponse) _then;

/// Create a copy of CashCategoryResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? nameFr = null,Object? nameAr = freezed,Object? requiresPerson = null,Object? requiresNote = null,Object? systemCode = freezed,Object? sortOrder = null,Object? isActive = null,Object? version = null,}) {
  return _then(_CashCategoryResponse(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,nameFr: null == nameFr ? _self.nameFr : nameFr // ignore: cast_nullable_to_non_nullable
as String,nameAr: freezed == nameAr ? _self.nameAr : nameAr // ignore: cast_nullable_to_non_nullable
as String?,requiresPerson: null == requiresPerson ? _self.requiresPerson : requiresPerson // ignore: cast_nullable_to_non_nullable
as bool,requiresNote: null == requiresNote ? _self.requiresNote : requiresNote // ignore: cast_nullable_to_non_nullable
as bool,systemCode: freezed == systemCode ? _self.systemCode : systemCode // ignore: cast_nullable_to_non_nullable
as String?,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
