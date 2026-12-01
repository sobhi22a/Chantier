// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'set_sub_status_body.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SetSubStatusBody {

 String? get subStatusId;
/// Create a copy of SetSubStatusBody
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SetSubStatusBodyCopyWith<SetSubStatusBody> get copyWith => _$SetSubStatusBodyCopyWithImpl<SetSubStatusBody>(this as SetSubStatusBody, _$identity);

  /// Serializes this SetSubStatusBody to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SetSubStatusBody&&(identical(other.subStatusId, subStatusId) || other.subStatusId == subStatusId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,subStatusId);

@override
String toString() {
  return 'SetSubStatusBody(subStatusId: $subStatusId)';
}


}

/// @nodoc
abstract mixin class $SetSubStatusBodyCopyWith<$Res>  {
  factory $SetSubStatusBodyCopyWith(SetSubStatusBody value, $Res Function(SetSubStatusBody) _then) = _$SetSubStatusBodyCopyWithImpl;
@useResult
$Res call({
 String? subStatusId
});



}
/// @nodoc
class _$SetSubStatusBodyCopyWithImpl<$Res>
    implements $SetSubStatusBodyCopyWith<$Res> {
  _$SetSubStatusBodyCopyWithImpl(this._self, this._then);

  final SetSubStatusBody _self;
  final $Res Function(SetSubStatusBody) _then;

/// Create a copy of SetSubStatusBody
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? subStatusId = freezed,}) {
  return _then(_self.copyWith(
subStatusId: freezed == subStatusId ? _self.subStatusId : subStatusId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _SetSubStatusBody implements SetSubStatusBody {
  const _SetSubStatusBody({this.subStatusId});
  factory _SetSubStatusBody.fromJson(Map<String, dynamic> json) => _$SetSubStatusBodyFromJson(json);

@override final  String? subStatusId;

/// Create a copy of SetSubStatusBody
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SetSubStatusBodyCopyWith<_SetSubStatusBody> get copyWith => __$SetSubStatusBodyCopyWithImpl<_SetSubStatusBody>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SetSubStatusBodyToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SetSubStatusBody&&(identical(other.subStatusId, subStatusId) || other.subStatusId == subStatusId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,subStatusId);

@override
String toString() {
  return 'SetSubStatusBody(subStatusId: $subStatusId)';
}


}

/// @nodoc
abstract mixin class _$SetSubStatusBodyCopyWith<$Res> implements $SetSubStatusBodyCopyWith<$Res> {
  factory _$SetSubStatusBodyCopyWith(_SetSubStatusBody value, $Res Function(_SetSubStatusBody) _then) = __$SetSubStatusBodyCopyWithImpl;
@override @useResult
$Res call({
 String? subStatusId
});



}
/// @nodoc
class __$SetSubStatusBodyCopyWithImpl<$Res>
    implements _$SetSubStatusBodyCopyWith<$Res> {
  __$SetSubStatusBodyCopyWithImpl(this._self, this._then);

  final _SetSubStatusBody _self;
  final $Res Function(_SetSubStatusBody) _then;

/// Create a copy of SetSubStatusBody
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? subStatusId = freezed,}) {
  return _then(_SetSubStatusBody(
subStatusId: freezed == subStatusId ? _self.subStatusId : subStatusId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
