// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'cash_site_ref.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CashSiteRef {

 String get siteId; String get code; String get name; String? get nameAr;
/// Create a copy of CashSiteRef
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CashSiteRefCopyWith<CashSiteRef> get copyWith => _$CashSiteRefCopyWithImpl<CashSiteRef>(this as CashSiteRef, _$identity);

  /// Serializes this CashSiteRef to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CashSiteRef&&(identical(other.siteId, siteId) || other.siteId == siteId)&&(identical(other.code, code) || other.code == code)&&(identical(other.name, name) || other.name == name)&&(identical(other.nameAr, nameAr) || other.nameAr == nameAr));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,siteId,code,name,nameAr);

@override
String toString() {
  return 'CashSiteRef(siteId: $siteId, code: $code, name: $name, nameAr: $nameAr)';
}


}

/// @nodoc
abstract mixin class $CashSiteRefCopyWith<$Res>  {
  factory $CashSiteRefCopyWith(CashSiteRef value, $Res Function(CashSiteRef) _then) = _$CashSiteRefCopyWithImpl;
@useResult
$Res call({
 String siteId, String code, String name, String? nameAr
});



}
/// @nodoc
class _$CashSiteRefCopyWithImpl<$Res>
    implements $CashSiteRefCopyWith<$Res> {
  _$CashSiteRefCopyWithImpl(this._self, this._then);

  final CashSiteRef _self;
  final $Res Function(CashSiteRef) _then;

/// Create a copy of CashSiteRef
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? siteId = null,Object? code = null,Object? name = null,Object? nameAr = freezed,}) {
  return _then(_self.copyWith(
siteId: null == siteId ? _self.siteId : siteId // ignore: cast_nullable_to_non_nullable
as String,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,nameAr: freezed == nameAr ? _self.nameAr : nameAr // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _CashSiteRef implements CashSiteRef {
  const _CashSiteRef({required this.siteId, required this.code, required this.name, required this.nameAr});
  factory _CashSiteRef.fromJson(Map<String, dynamic> json) => _$CashSiteRefFromJson(json);

@override final  String siteId;
@override final  String code;
@override final  String name;
@override final  String? nameAr;

/// Create a copy of CashSiteRef
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CashSiteRefCopyWith<_CashSiteRef> get copyWith => __$CashSiteRefCopyWithImpl<_CashSiteRef>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CashSiteRefToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CashSiteRef&&(identical(other.siteId, siteId) || other.siteId == siteId)&&(identical(other.code, code) || other.code == code)&&(identical(other.name, name) || other.name == name)&&(identical(other.nameAr, nameAr) || other.nameAr == nameAr));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,siteId,code,name,nameAr);

@override
String toString() {
  return 'CashSiteRef(siteId: $siteId, code: $code, name: $name, nameAr: $nameAr)';
}


}

/// @nodoc
abstract mixin class _$CashSiteRefCopyWith<$Res> implements $CashSiteRefCopyWith<$Res> {
  factory _$CashSiteRefCopyWith(_CashSiteRef value, $Res Function(_CashSiteRef) _then) = __$CashSiteRefCopyWithImpl;
@override @useResult
$Res call({
 String siteId, String code, String name, String? nameAr
});



}
/// @nodoc
class __$CashSiteRefCopyWithImpl<$Res>
    implements _$CashSiteRefCopyWith<$Res> {
  __$CashSiteRefCopyWithImpl(this._self, this._then);

  final _CashSiteRef _self;
  final $Res Function(_CashSiteRef) _then;

/// Create a copy of CashSiteRef
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? siteId = null,Object? code = null,Object? name = null,Object? nameAr = freezed,}) {
  return _then(_CashSiteRef(
siteId: null == siteId ? _self.siteId : siteId // ignore: cast_nullable_to_non_nullable
as String,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,nameAr: freezed == nameAr ? _self.nameAr : nameAr // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
