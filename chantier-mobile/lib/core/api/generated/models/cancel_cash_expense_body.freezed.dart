// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'cancel_cash_expense_body.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CancelCashExpenseBody {

/// Motif de la liste `expenseCancellation`.
 String get reasonCode;/// Obligatoire avec le motif `Other`.
 String? get reasonNote;
/// Create a copy of CancelCashExpenseBody
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CancelCashExpenseBodyCopyWith<CancelCashExpenseBody> get copyWith => _$CancelCashExpenseBodyCopyWithImpl<CancelCashExpenseBody>(this as CancelCashExpenseBody, _$identity);

  /// Serializes this CancelCashExpenseBody to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CancelCashExpenseBody&&(identical(other.reasonCode, reasonCode) || other.reasonCode == reasonCode)&&(identical(other.reasonNote, reasonNote) || other.reasonNote == reasonNote));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,reasonCode,reasonNote);

@override
String toString() {
  return 'CancelCashExpenseBody(reasonCode: $reasonCode, reasonNote: $reasonNote)';
}


}

/// @nodoc
abstract mixin class $CancelCashExpenseBodyCopyWith<$Res>  {
  factory $CancelCashExpenseBodyCopyWith(CancelCashExpenseBody value, $Res Function(CancelCashExpenseBody) _then) = _$CancelCashExpenseBodyCopyWithImpl;
@useResult
$Res call({
 String reasonCode, String? reasonNote
});



}
/// @nodoc
class _$CancelCashExpenseBodyCopyWithImpl<$Res>
    implements $CancelCashExpenseBodyCopyWith<$Res> {
  _$CancelCashExpenseBodyCopyWithImpl(this._self, this._then);

  final CancelCashExpenseBody _self;
  final $Res Function(CancelCashExpenseBody) _then;

/// Create a copy of CancelCashExpenseBody
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? reasonCode = null,Object? reasonNote = freezed,}) {
  return _then(_self.copyWith(
reasonCode: null == reasonCode ? _self.reasonCode : reasonCode // ignore: cast_nullable_to_non_nullable
as String,reasonNote: freezed == reasonNote ? _self.reasonNote : reasonNote // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _CancelCashExpenseBody implements CancelCashExpenseBody {
  const _CancelCashExpenseBody({required this.reasonCode, this.reasonNote});
  factory _CancelCashExpenseBody.fromJson(Map<String, dynamic> json) => _$CancelCashExpenseBodyFromJson(json);

/// Motif de la liste `expenseCancellation`.
@override final  String reasonCode;
/// Obligatoire avec le motif `Other`.
@override final  String? reasonNote;

/// Create a copy of CancelCashExpenseBody
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CancelCashExpenseBodyCopyWith<_CancelCashExpenseBody> get copyWith => __$CancelCashExpenseBodyCopyWithImpl<_CancelCashExpenseBody>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CancelCashExpenseBodyToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CancelCashExpenseBody&&(identical(other.reasonCode, reasonCode) || other.reasonCode == reasonCode)&&(identical(other.reasonNote, reasonNote) || other.reasonNote == reasonNote));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,reasonCode,reasonNote);

@override
String toString() {
  return 'CancelCashExpenseBody(reasonCode: $reasonCode, reasonNote: $reasonNote)';
}


}

/// @nodoc
abstract mixin class _$CancelCashExpenseBodyCopyWith<$Res> implements $CancelCashExpenseBodyCopyWith<$Res> {
  factory _$CancelCashExpenseBodyCopyWith(_CancelCashExpenseBody value, $Res Function(_CancelCashExpenseBody) _then) = __$CancelCashExpenseBodyCopyWithImpl;
@override @useResult
$Res call({
 String reasonCode, String? reasonNote
});



}
/// @nodoc
class __$CancelCashExpenseBodyCopyWithImpl<$Res>
    implements _$CancelCashExpenseBodyCopyWith<$Res> {
  __$CancelCashExpenseBodyCopyWithImpl(this._self, this._then);

  final _CancelCashExpenseBody _self;
  final $Res Function(_CancelCashExpenseBody) _then;

/// Create a copy of CancelCashExpenseBody
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? reasonCode = null,Object? reasonNote = freezed,}) {
  return _then(_CancelCashExpenseBody(
reasonCode: null == reasonCode ? _self.reasonCode : reasonCode // ignore: cast_nullable_to_non_nullable
as String,reasonNote: freezed == reasonNote ? _self.reasonNote : reasonNote // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
