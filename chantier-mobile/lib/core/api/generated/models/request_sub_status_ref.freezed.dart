// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'request_sub_status_ref.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$RequestSubStatusRef {

 String get id; String get nameFr; String? get nameAr; String get color;
/// Create a copy of RequestSubStatusRef
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RequestSubStatusRefCopyWith<RequestSubStatusRef> get copyWith => _$RequestSubStatusRefCopyWithImpl<RequestSubStatusRef>(this as RequestSubStatusRef, _$identity);

  /// Serializes this RequestSubStatusRef to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RequestSubStatusRef&&(identical(other.id, id) || other.id == id)&&(identical(other.nameFr, nameFr) || other.nameFr == nameFr)&&(identical(other.nameAr, nameAr) || other.nameAr == nameAr)&&(identical(other.color, color) || other.color == color));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,nameFr,nameAr,color);

@override
String toString() {
  return 'RequestSubStatusRef(id: $id, nameFr: $nameFr, nameAr: $nameAr, color: $color)';
}


}

/// @nodoc
abstract mixin class $RequestSubStatusRefCopyWith<$Res>  {
  factory $RequestSubStatusRefCopyWith(RequestSubStatusRef value, $Res Function(RequestSubStatusRef) _then) = _$RequestSubStatusRefCopyWithImpl;
@useResult
$Res call({
 String id, String nameFr, String? nameAr, String color
});



}
/// @nodoc
class _$RequestSubStatusRefCopyWithImpl<$Res>
    implements $RequestSubStatusRefCopyWith<$Res> {
  _$RequestSubStatusRefCopyWithImpl(this._self, this._then);

  final RequestSubStatusRef _self;
  final $Res Function(RequestSubStatusRef) _then;

/// Create a copy of RequestSubStatusRef
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? nameFr = null,Object? nameAr = freezed,Object? color = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,nameFr: null == nameFr ? _self.nameFr : nameFr // ignore: cast_nullable_to_non_nullable
as String,nameAr: freezed == nameAr ? _self.nameAr : nameAr // ignore: cast_nullable_to_non_nullable
as String?,color: null == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _RequestSubStatusRef implements RequestSubStatusRef {
  const _RequestSubStatusRef({required this.id, required this.nameFr, required this.nameAr, required this.color});
  factory _RequestSubStatusRef.fromJson(Map<String, dynamic> json) => _$RequestSubStatusRefFromJson(json);

@override final  String id;
@override final  String nameFr;
@override final  String? nameAr;
@override final  String color;

/// Create a copy of RequestSubStatusRef
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RequestSubStatusRefCopyWith<_RequestSubStatusRef> get copyWith => __$RequestSubStatusRefCopyWithImpl<_RequestSubStatusRef>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RequestSubStatusRefToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _RequestSubStatusRef&&(identical(other.id, id) || other.id == id)&&(identical(other.nameFr, nameFr) || other.nameFr == nameFr)&&(identical(other.nameAr, nameAr) || other.nameAr == nameAr)&&(identical(other.color, color) || other.color == color));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,nameFr,nameAr,color);

@override
String toString() {
  return 'RequestSubStatusRef(id: $id, nameFr: $nameFr, nameAr: $nameAr, color: $color)';
}


}

/// @nodoc
abstract mixin class _$RequestSubStatusRefCopyWith<$Res> implements $RequestSubStatusRefCopyWith<$Res> {
  factory _$RequestSubStatusRefCopyWith(_RequestSubStatusRef value, $Res Function(_RequestSubStatusRef) _then) = __$RequestSubStatusRefCopyWithImpl;
@override @useResult
$Res call({
 String id, String nameFr, String? nameAr, String color
});



}
/// @nodoc
class __$RequestSubStatusRefCopyWithImpl<$Res>
    implements _$RequestSubStatusRefCopyWith<$Res> {
  __$RequestSubStatusRefCopyWithImpl(this._self, this._then);

  final _RequestSubStatusRef _self;
  final $Res Function(_RequestSubStatusRef) _then;

/// Create a copy of RequestSubStatusRef
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? nameFr = null,Object? nameAr = freezed,Object? color = null,}) {
  return _then(_RequestSubStatusRef(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,nameFr: null == nameFr ? _self.nameFr : nameFr // ignore: cast_nullable_to_non_nullable
as String,nameAr: freezed == nameAr ? _self.nameAr : nameAr // ignore: cast_nullable_to_non_nullable
as String?,color: null == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
