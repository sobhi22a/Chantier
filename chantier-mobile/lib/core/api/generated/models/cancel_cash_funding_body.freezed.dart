// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'cancel_cash_funding_body.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CancelCashFundingBody {

 String get reasonNote;
/// Create a copy of CancelCashFundingBody
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CancelCashFundingBodyCopyWith<CancelCashFundingBody> get copyWith => _$CancelCashFundingBodyCopyWithImpl<CancelCashFundingBody>(this as CancelCashFundingBody, _$identity);

  /// Serializes this CancelCashFundingBody to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CancelCashFundingBody&&(identical(other.reasonNote, reasonNote) || other.reasonNote == reasonNote));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,reasonNote);

@override
String toString() {
  return 'CancelCashFundingBody(reasonNote: $reasonNote)';
}


}

/// @nodoc
abstract mixin class $CancelCashFundingBodyCopyWith<$Res>  {
  factory $CancelCashFundingBodyCopyWith(CancelCashFundingBody value, $Res Function(CancelCashFundingBody) _then) = _$CancelCashFundingBodyCopyWithImpl;
@useResult
$Res call({
 String reasonNote
});



}
/// @nodoc
class _$CancelCashFundingBodyCopyWithImpl<$Res>
    implements $CancelCashFundingBodyCopyWith<$Res> {
  _$CancelCashFundingBodyCopyWithImpl(this._self, this._then);

  final CancelCashFundingBody _self;
  final $Res Function(CancelCashFundingBody) _then;

/// Create a copy of CancelCashFundingBody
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

class _CancelCashFundingBody implements CancelCashFundingBody {
  const _CancelCashFundingBody({required this.reasonNote});
  factory _CancelCashFundingBody.fromJson(Map<String, dynamic> json) => _$CancelCashFundingBodyFromJson(json);

@override final  String reasonNote;

/// Create a copy of CancelCashFundingBody
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CancelCashFundingBodyCopyWith<_CancelCashFundingBody> get copyWith => __$CancelCashFundingBodyCopyWithImpl<_CancelCashFundingBody>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CancelCashFundingBodyToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CancelCashFundingBody&&(identical(other.reasonNote, reasonNote) || other.reasonNote == reasonNote));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,reasonNote);

@override
String toString() {
  return 'CancelCashFundingBody(reasonNote: $reasonNote)';
}


}

/// @nodoc
abstract mixin class _$CancelCashFundingBodyCopyWith<$Res> implements $CancelCashFundingBodyCopyWith<$Res> {
  factory _$CancelCashFundingBodyCopyWith(_CancelCashFundingBody value, $Res Function(_CancelCashFundingBody) _then) = __$CancelCashFundingBodyCopyWithImpl;
@override @useResult
$Res call({
 String reasonNote
});



}
/// @nodoc
class __$CancelCashFundingBodyCopyWithImpl<$Res>
    implements _$CancelCashFundingBodyCopyWith<$Res> {
  __$CancelCashFundingBodyCopyWithImpl(this._self, this._then);

  final _CancelCashFundingBody _self;
  final $Res Function(_CancelCashFundingBody) _then;

/// Create a copy of CancelCashFundingBody
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? reasonNote = null,}) {
  return _then(_CancelCashFundingBody(
reasonNote: null == reasonNote ? _self.reasonNote : reasonNote // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
