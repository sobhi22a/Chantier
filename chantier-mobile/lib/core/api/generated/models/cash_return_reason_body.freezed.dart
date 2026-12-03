// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'cash_return_reason_body.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CashReturnReasonBody {

 String get reasonNote;
/// Create a copy of CashReturnReasonBody
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CashReturnReasonBodyCopyWith<CashReturnReasonBody> get copyWith => _$CashReturnReasonBodyCopyWithImpl<CashReturnReasonBody>(this as CashReturnReasonBody, _$identity);

  /// Serializes this CashReturnReasonBody to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CashReturnReasonBody&&(identical(other.reasonNote, reasonNote) || other.reasonNote == reasonNote));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,reasonNote);

@override
String toString() {
  return 'CashReturnReasonBody(reasonNote: $reasonNote)';
}


}

/// @nodoc
abstract mixin class $CashReturnReasonBodyCopyWith<$Res>  {
  factory $CashReturnReasonBodyCopyWith(CashReturnReasonBody value, $Res Function(CashReturnReasonBody) _then) = _$CashReturnReasonBodyCopyWithImpl;
@useResult
$Res call({
 String reasonNote
});



}
/// @nodoc
class _$CashReturnReasonBodyCopyWithImpl<$Res>
    implements $CashReturnReasonBodyCopyWith<$Res> {
  _$CashReturnReasonBodyCopyWithImpl(this._self, this._then);

  final CashReturnReasonBody _self;
  final $Res Function(CashReturnReasonBody) _then;

/// Create a copy of CashReturnReasonBody
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? reasonNote = null,}) {
  return _then(_self.copyWith(
reasonNote: null == reasonNote ? _self.reasonNote : reasonNote // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _CashReturnReasonBody implements CashReturnReasonBody {
  const _CashReturnReasonBody({required this.reasonNote});
  factory _CashReturnReasonBody.fromJson(Map<String, dynamic> json) => _$CashReturnReasonBodyFromJson(json);

@override final  String reasonNote;

/// Create a copy of CashReturnReasonBody
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CashReturnReasonBodyCopyWith<_CashReturnReasonBody> get copyWith => __$CashReturnReasonBodyCopyWithImpl<_CashReturnReasonBody>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CashReturnReasonBodyToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CashReturnReasonBody&&(identical(other.reasonNote, reasonNote) || other.reasonNote == reasonNote));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,reasonNote);

@override
String toString() {
  return 'CashReturnReasonBody(reasonNote: $reasonNote)';
}


}

/// @nodoc
abstract mixin class _$CashReturnReasonBodyCopyWith<$Res> implements $CashReturnReasonBodyCopyWith<$Res> {
  factory _$CashReturnReasonBodyCopyWith(_CashReturnReasonBody value, $Res Function(_CashReturnReasonBody) _then) = __$CashReturnReasonBodyCopyWithImpl;
@override @useResult
$Res call({
 String reasonNote
});



}
/// @nodoc
class __$CashReturnReasonBodyCopyWithImpl<$Res>
    implements _$CashReturnReasonBodyCopyWith<$Res> {
  __$CashReturnReasonBodyCopyWithImpl(this._self, this._then);

  final _CashReturnReasonBody _self;
  final $Res Function(_CashReturnReasonBody) _then;

/// Create a copy of CashReturnReasonBody
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? reasonNote = null,}) {
  return _then(_CashReturnReasonBody(
reasonNote: null == reasonNote ? _self.reasonNote : reasonNote // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
