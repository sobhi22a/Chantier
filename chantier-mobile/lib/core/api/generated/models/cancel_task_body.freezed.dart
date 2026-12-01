// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'cancel_task_body.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CancelTaskBody {

/// Motif obligatoire.
 String get reason;
/// Create a copy of CancelTaskBody
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CancelTaskBodyCopyWith<CancelTaskBody> get copyWith => _$CancelTaskBodyCopyWithImpl<CancelTaskBody>(this as CancelTaskBody, _$identity);

  /// Serializes this CancelTaskBody to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CancelTaskBody&&(identical(other.reason, reason) || other.reason == reason));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,reason);

@override
String toString() {
  return 'CancelTaskBody(reason: $reason)';
}


}

/// @nodoc
abstract mixin class $CancelTaskBodyCopyWith<$Res>  {
  factory $CancelTaskBodyCopyWith(CancelTaskBody value, $Res Function(CancelTaskBody) _then) = _$CancelTaskBodyCopyWithImpl;
@useResult
$Res call({
 String reason
});



}
/// @nodoc
class _$CancelTaskBodyCopyWithImpl<$Res>
    implements $CancelTaskBodyCopyWith<$Res> {
  _$CancelTaskBodyCopyWithImpl(this._self, this._then);

  final CancelTaskBody _self;
  final $Res Function(CancelTaskBody) _then;

/// Create a copy of CancelTaskBody
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? reason = null,}) {
  return _then(_self.copyWith(
reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _CancelTaskBody implements CancelTaskBody {
  const _CancelTaskBody({required this.reason});
  factory _CancelTaskBody.fromJson(Map<String, dynamic> json) => _$CancelTaskBodyFromJson(json);

/// Motif obligatoire.
@override final  String reason;

/// Create a copy of CancelTaskBody
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CancelTaskBodyCopyWith<_CancelTaskBody> get copyWith => __$CancelTaskBodyCopyWithImpl<_CancelTaskBody>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CancelTaskBodyToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CancelTaskBody&&(identical(other.reason, reason) || other.reason == reason));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,reason);

@override
String toString() {
  return 'CancelTaskBody(reason: $reason)';
}


}

/// @nodoc
abstract mixin class _$CancelTaskBodyCopyWith<$Res> implements $CancelTaskBodyCopyWith<$Res> {
  factory _$CancelTaskBodyCopyWith(_CancelTaskBody value, $Res Function(_CancelTaskBody) _then) = __$CancelTaskBodyCopyWithImpl;
@override @useResult
$Res call({
 String reason
});



}
/// @nodoc
class __$CancelTaskBodyCopyWithImpl<$Res>
    implements _$CancelTaskBodyCopyWith<$Res> {
  __$CancelTaskBodyCopyWithImpl(this._self, this._then);

  final _CancelTaskBody _self;
  final $Res Function(_CancelTaskBody) _then;

/// Create a copy of CancelTaskBody
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? reason = null,}) {
  return _then(_CancelTaskBody(
reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
