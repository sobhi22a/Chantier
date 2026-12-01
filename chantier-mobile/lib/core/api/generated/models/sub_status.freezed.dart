// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'sub_status.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SubStatus {

 String get id; String get nameFr; String? get nameAr; String get color;
/// Create a copy of SubStatus
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SubStatusCopyWith<SubStatus> get copyWith => _$SubStatusCopyWithImpl<SubStatus>(this as SubStatus, _$identity);

  /// Serializes this SubStatus to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SubStatus&&(identical(other.id, id) || other.id == id)&&(identical(other.nameFr, nameFr) || other.nameFr == nameFr)&&(identical(other.nameAr, nameAr) || other.nameAr == nameAr)&&(identical(other.color, color) || other.color == color));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,nameFr,nameAr,color);

@override
String toString() {
  return 'SubStatus(id: $id, nameFr: $nameFr, nameAr: $nameAr, color: $color)';
}


}

/// @nodoc
abstract mixin class $SubStatusCopyWith<$Res>  {
  factory $SubStatusCopyWith(SubStatus value, $Res Function(SubStatus) _then) = _$SubStatusCopyWithImpl;
@useResult
$Res call({
 String id, String nameFr, String? nameAr, String color
});



}
/// @nodoc
class _$SubStatusCopyWithImpl<$Res>
    implements $SubStatusCopyWith<$Res> {
  _$SubStatusCopyWithImpl(this._self, this._then);

  final SubStatus _self;
  final $Res Function(SubStatus) _then;

/// Create a copy of SubStatus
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

class _SubStatus implements SubStatus {
  const _SubStatus({required this.id, required this.nameFr, required this.nameAr, required this.color});
  factory _SubStatus.fromJson(Map<String, dynamic> json) => _$SubStatusFromJson(json);

@override final  String id;
@override final  String nameFr;
@override final  String? nameAr;
@override final  String color;

/// Create a copy of SubStatus
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SubStatusCopyWith<_SubStatus> get copyWith => __$SubStatusCopyWithImpl<_SubStatus>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SubStatusToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SubStatus&&(identical(other.id, id) || other.id == id)&&(identical(other.nameFr, nameFr) || other.nameFr == nameFr)&&(identical(other.nameAr, nameAr) || other.nameAr == nameAr)&&(identical(other.color, color) || other.color == color));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,nameFr,nameAr,color);

@override
String toString() {
  return 'SubStatus(id: $id, nameFr: $nameFr, nameAr: $nameAr, color: $color)';
}


}

/// @nodoc
abstract mixin class _$SubStatusCopyWith<$Res> implements $SubStatusCopyWith<$Res> {
  factory _$SubStatusCopyWith(_SubStatus value, $Res Function(_SubStatus) _then) = __$SubStatusCopyWithImpl;
@override @useResult
$Res call({
 String id, String nameFr, String? nameAr, String color
});



}
/// @nodoc
class __$SubStatusCopyWithImpl<$Res>
    implements _$SubStatusCopyWith<$Res> {
  __$SubStatusCopyWithImpl(this._self, this._then);

  final _SubStatus _self;
  final $Res Function(_SubStatus) _then;

/// Create a copy of SubStatus
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? nameFr = null,Object? nameAr = freezed,Object? color = null,}) {
  return _then(_SubStatus(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,nameFr: null == nameFr ? _self.nameFr : nameFr // ignore: cast_nullable_to_non_nullable
as String,nameAr: freezed == nameAr ? _self.nameAr : nameAr // ignore: cast_nullable_to_non_nullable
as String?,color: null == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
