// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'cash_advance_site.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CashAdvanceSite {

 String get siteId; String get siteCode; double get total; double get rejectedTotal;
/// Create a copy of CashAdvanceSite
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CashAdvanceSiteCopyWith<CashAdvanceSite> get copyWith => _$CashAdvanceSiteCopyWithImpl<CashAdvanceSite>(this as CashAdvanceSite, _$identity);

  /// Serializes this CashAdvanceSite to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CashAdvanceSite&&(identical(other.siteId, siteId) || other.siteId == siteId)&&(identical(other.siteCode, siteCode) || other.siteCode == siteCode)&&(identical(other.total, total) || other.total == total)&&(identical(other.rejectedTotal, rejectedTotal) || other.rejectedTotal == rejectedTotal));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,siteId,siteCode,total,rejectedTotal);

@override
String toString() {
  return 'CashAdvanceSite(siteId: $siteId, siteCode: $siteCode, total: $total, rejectedTotal: $rejectedTotal)';
}


}

/// @nodoc
abstract mixin class $CashAdvanceSiteCopyWith<$Res>  {
  factory $CashAdvanceSiteCopyWith(CashAdvanceSite value, $Res Function(CashAdvanceSite) _then) = _$CashAdvanceSiteCopyWithImpl;
@useResult
$Res call({
 String siteId, String siteCode, double total, double rejectedTotal
});



}
/// @nodoc
class _$CashAdvanceSiteCopyWithImpl<$Res>
    implements $CashAdvanceSiteCopyWith<$Res> {
  _$CashAdvanceSiteCopyWithImpl(this._self, this._then);

  final CashAdvanceSite _self;
  final $Res Function(CashAdvanceSite) _then;

/// Create a copy of CashAdvanceSite
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? siteId = null,Object? siteCode = null,Object? total = null,Object? rejectedTotal = null,}) {
  return _then(_self.copyWith(
siteId: null == siteId ? _self.siteId : siteId // ignore: cast_nullable_to_non_nullable
as String,siteCode: null == siteCode ? _self.siteCode : siteCode // ignore: cast_nullable_to_non_nullable
as String,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as double,rejectedTotal: null == rejectedTotal ? _self.rejectedTotal : rejectedTotal // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _CashAdvanceSite implements CashAdvanceSite {
  const _CashAdvanceSite({required this.siteId, required this.siteCode, required this.total, required this.rejectedTotal});
  factory _CashAdvanceSite.fromJson(Map<String, dynamic> json) => _$CashAdvanceSiteFromJson(json);

@override final  String siteId;
@override final  String siteCode;
@override final  double total;
@override final  double rejectedTotal;

/// Create a copy of CashAdvanceSite
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CashAdvanceSiteCopyWith<_CashAdvanceSite> get copyWith => __$CashAdvanceSiteCopyWithImpl<_CashAdvanceSite>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CashAdvanceSiteToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CashAdvanceSite&&(identical(other.siteId, siteId) || other.siteId == siteId)&&(identical(other.siteCode, siteCode) || other.siteCode == siteCode)&&(identical(other.total, total) || other.total == total)&&(identical(other.rejectedTotal, rejectedTotal) || other.rejectedTotal == rejectedTotal));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,siteId,siteCode,total,rejectedTotal);

@override
String toString() {
  return 'CashAdvanceSite(siteId: $siteId, siteCode: $siteCode, total: $total, rejectedTotal: $rejectedTotal)';
}


}

/// @nodoc
abstract mixin class _$CashAdvanceSiteCopyWith<$Res> implements $CashAdvanceSiteCopyWith<$Res> {
  factory _$CashAdvanceSiteCopyWith(_CashAdvanceSite value, $Res Function(_CashAdvanceSite) _then) = __$CashAdvanceSiteCopyWithImpl;
@override @useResult
$Res call({
 String siteId, String siteCode, double total, double rejectedTotal
});



}
/// @nodoc
class __$CashAdvanceSiteCopyWithImpl<$Res>
    implements _$CashAdvanceSiteCopyWith<$Res> {
  __$CashAdvanceSiteCopyWithImpl(this._self, this._then);

  final _CashAdvanceSite _self;
  final $Res Function(_CashAdvanceSite) _then;

/// Create a copy of CashAdvanceSite
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? siteId = null,Object? siteCode = null,Object? total = null,Object? rejectedTotal = null,}) {
  return _then(_CashAdvanceSite(
siteId: null == siteId ? _self.siteId : siteId // ignore: cast_nullable_to_non_nullable
as String,siteCode: null == siteCode ? _self.siteCode : siteCode // ignore: cast_nullable_to_non_nullable
as String,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as double,rejectedTotal: null == rejectedTotal ? _self.rejectedTotal : rejectedTotal // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

// dart format on
