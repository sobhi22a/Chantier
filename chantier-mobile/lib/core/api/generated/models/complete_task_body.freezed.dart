// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'complete_task_body.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CompleteTaskBody {

/// Date de fin réelle, jamais dans le futur.
 DateTime? get completedOn;
/// Create a copy of CompleteTaskBody
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CompleteTaskBodyCopyWith<CompleteTaskBody> get copyWith => _$CompleteTaskBodyCopyWithImpl<CompleteTaskBody>(this as CompleteTaskBody, _$identity);

  /// Serializes this CompleteTaskBody to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CompleteTaskBody&&(identical(other.completedOn, completedOn) || other.completedOn == completedOn));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,completedOn);

@override
String toString() {
  return 'CompleteTaskBody(completedOn: $completedOn)';
}


}

/// @nodoc
abstract mixin class $CompleteTaskBodyCopyWith<$Res>  {
  factory $CompleteTaskBodyCopyWith(CompleteTaskBody value, $Res Function(CompleteTaskBody) _then) = _$CompleteTaskBodyCopyWithImpl;
@useResult
$Res call({
 DateTime? completedOn
});



}
/// @nodoc
class _$CompleteTaskBodyCopyWithImpl<$Res>
    implements $CompleteTaskBodyCopyWith<$Res> {
  _$CompleteTaskBodyCopyWithImpl(this._self, this._then);

  final CompleteTaskBody _self;
  final $Res Function(CompleteTaskBody) _then;

/// Create a copy of CompleteTaskBody
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? completedOn = freezed,}) {
  return _then(_self.copyWith(
completedOn: freezed == completedOn ? _self.completedOn : completedOn // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _CompleteTaskBody implements CompleteTaskBody {
  const _CompleteTaskBody({required this.completedOn});
  factory _CompleteTaskBody.fromJson(Map<String, dynamic> json) => _$CompleteTaskBodyFromJson(json);

/// Date de fin réelle, jamais dans le futur.
@override final  DateTime? completedOn;

/// Create a copy of CompleteTaskBody
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CompleteTaskBodyCopyWith<_CompleteTaskBody> get copyWith => __$CompleteTaskBodyCopyWithImpl<_CompleteTaskBody>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CompleteTaskBodyToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CompleteTaskBody&&(identical(other.completedOn, completedOn) || other.completedOn == completedOn));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,completedOn);

@override
String toString() {
  return 'CompleteTaskBody(completedOn: $completedOn)';
}


}

/// @nodoc
abstract mixin class _$CompleteTaskBodyCopyWith<$Res> implements $CompleteTaskBodyCopyWith<$Res> {
  factory _$CompleteTaskBodyCopyWith(_CompleteTaskBody value, $Res Function(_CompleteTaskBody) _then) = __$CompleteTaskBodyCopyWithImpl;
@override @useResult
$Res call({
 DateTime? completedOn
});



}
/// @nodoc
class __$CompleteTaskBodyCopyWithImpl<$Res>
    implements _$CompleteTaskBodyCopyWith<$Res> {
  __$CompleteTaskBodyCopyWithImpl(this._self, this._then);

  final _CompleteTaskBody _self;
  final $Res Function(_CompleteTaskBody) _then;

/// Create a copy of CompleteTaskBody
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? completedOn = freezed,}) {
  return _then(_CompleteTaskBody(
completedOn: freezed == completedOn ? _self.completedOn : completedOn // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
