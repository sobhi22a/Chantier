// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'cash_person_ref.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CashPersonRef {

 String get userId; String get fullName;
/// Create a copy of CashPersonRef
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CashPersonRefCopyWith<CashPersonRef> get copyWith => _$CashPersonRefCopyWithImpl<CashPersonRef>(this as CashPersonRef, _$identity);

  /// Serializes this CashPersonRef to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CashPersonRef&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.fullName, fullName) || other.fullName == fullName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,userId,fullName);

@override
String toString() {
  return 'CashPersonRef(userId: $userId, fullName: $fullName)';
}


}

/// @nodoc
abstract mixin class $CashPersonRefCopyWith<$Res>  {
  factory $CashPersonRefCopyWith(CashPersonRef value, $Res Function(CashPersonRef) _then) = _$CashPersonRefCopyWithImpl;
@useResult
$Res call({
 String userId, String fullName
});



}
/// @nodoc
class _$CashPersonRefCopyWithImpl<$Res>
    implements $CashPersonRefCopyWith<$Res> {
  _$CashPersonRefCopyWithImpl(this._self, this._then);

  final CashPersonRef _self;
  final $Res Function(CashPersonRef) _then;

/// Create a copy of CashPersonRef
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? userId = null,Object? fullName = null,}) {
  return _then(_self.copyWith(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _CashPersonRef implements CashPersonRef {
  const _CashPersonRef({required this.userId, required this.fullName});
  factory _CashPersonRef.fromJson(Map<String, dynamic> json) => _$CashPersonRefFromJson(json);

@override final  String userId;
@override final  String fullName;

/// Create a copy of CashPersonRef
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CashPersonRefCopyWith<_CashPersonRef> get copyWith => __$CashPersonRefCopyWithImpl<_CashPersonRef>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CashPersonRefToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CashPersonRef&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.fullName, fullName) || other.fullName == fullName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,userId,fullName);

@override
String toString() {
  return 'CashPersonRef(userId: $userId, fullName: $fullName)';
}


}

/// @nodoc
abstract mixin class _$CashPersonRefCopyWith<$Res> implements $CashPersonRefCopyWith<$Res> {
  factory _$CashPersonRefCopyWith(_CashPersonRef value, $Res Function(_CashPersonRef) _then) = __$CashPersonRefCopyWithImpl;
@override @useResult
$Res call({
 String userId, String fullName
});



}
/// @nodoc
class __$CashPersonRefCopyWithImpl<$Res>
    implements _$CashPersonRefCopyWith<$Res> {
  __$CashPersonRefCopyWithImpl(this._self, this._then);

  final _CashPersonRef _self;
  final $Res Function(_CashPersonRef) _then;

/// Create a copy of CashPersonRef
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? userId = null,Object? fullName = null,}) {
  return _then(_CashPersonRef(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
