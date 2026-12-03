// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'review_cash_expense_body.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ReviewCashExpenseBody {

/// Version de la dépense lue.
 String get version;/// Rejet seulement : motif de la liste `expenseRejection` de `GET /settings/cash`.
 String? get reasonCode;/// Obligatoire pour une demande de complément et l'annulation d'un contrôle ; avec le motif `Other` d'un rejet.
 String? get reasonNote;
/// Create a copy of ReviewCashExpenseBody
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReviewCashExpenseBodyCopyWith<ReviewCashExpenseBody> get copyWith => _$ReviewCashExpenseBodyCopyWithImpl<ReviewCashExpenseBody>(this as ReviewCashExpenseBody, _$identity);

  /// Serializes this ReviewCashExpenseBody to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReviewCashExpenseBody&&(identical(other.version, version) || other.version == version)&&(identical(other.reasonCode, reasonCode) || other.reasonCode == reasonCode)&&(identical(other.reasonNote, reasonNote) || other.reasonNote == reasonNote));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,version,reasonCode,reasonNote);

@override
String toString() {
  return 'ReviewCashExpenseBody(version: $version, reasonCode: $reasonCode, reasonNote: $reasonNote)';
}


}

/// @nodoc
abstract mixin class $ReviewCashExpenseBodyCopyWith<$Res>  {
  factory $ReviewCashExpenseBodyCopyWith(ReviewCashExpenseBody value, $Res Function(ReviewCashExpenseBody) _then) = _$ReviewCashExpenseBodyCopyWithImpl;
@useResult
$Res call({
 String version, String? reasonCode, String? reasonNote
});



}
/// @nodoc
class _$ReviewCashExpenseBodyCopyWithImpl<$Res>
    implements $ReviewCashExpenseBodyCopyWith<$Res> {
  _$ReviewCashExpenseBodyCopyWithImpl(this._self, this._then);

  final ReviewCashExpenseBody _self;
  final $Res Function(ReviewCashExpenseBody) _then;

/// Create a copy of ReviewCashExpenseBody
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? version = null,Object? reasonCode = freezed,Object? reasonNote = freezed,}) {
  return _then(_self.copyWith(
version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,reasonCode: freezed == reasonCode ? _self.reasonCode : reasonCode // ignore: cast_nullable_to_non_nullable
as String?,reasonNote: freezed == reasonNote ? _self.reasonNote : reasonNote // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _ReviewCashExpenseBody implements ReviewCashExpenseBody {
  const _ReviewCashExpenseBody({required this.version, this.reasonCode, this.reasonNote});
  factory _ReviewCashExpenseBody.fromJson(Map<String, dynamic> json) => _$ReviewCashExpenseBodyFromJson(json);

/// Version de la dépense lue.
@override final  String version;
/// Rejet seulement : motif de la liste `expenseRejection` de `GET /settings/cash`.
@override final  String? reasonCode;
/// Obligatoire pour une demande de complément et l'annulation d'un contrôle ; avec le motif `Other` d'un rejet.
@override final  String? reasonNote;

/// Create a copy of ReviewCashExpenseBody
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReviewCashExpenseBodyCopyWith<_ReviewCashExpenseBody> get copyWith => __$ReviewCashExpenseBodyCopyWithImpl<_ReviewCashExpenseBody>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ReviewCashExpenseBodyToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReviewCashExpenseBody&&(identical(other.version, version) || other.version == version)&&(identical(other.reasonCode, reasonCode) || other.reasonCode == reasonCode)&&(identical(other.reasonNote, reasonNote) || other.reasonNote == reasonNote));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,version,reasonCode,reasonNote);

@override
String toString() {
  return 'ReviewCashExpenseBody(version: $version, reasonCode: $reasonCode, reasonNote: $reasonNote)';
}


}

/// @nodoc
abstract mixin class _$ReviewCashExpenseBodyCopyWith<$Res> implements $ReviewCashExpenseBodyCopyWith<$Res> {
  factory _$ReviewCashExpenseBodyCopyWith(_ReviewCashExpenseBody value, $Res Function(_ReviewCashExpenseBody) _then) = __$ReviewCashExpenseBodyCopyWithImpl;
@override @useResult
$Res call({
 String version, String? reasonCode, String? reasonNote
});



}
/// @nodoc
class __$ReviewCashExpenseBodyCopyWithImpl<$Res>
    implements _$ReviewCashExpenseBodyCopyWith<$Res> {
  __$ReviewCashExpenseBodyCopyWithImpl(this._self, this._then);

  final _ReviewCashExpenseBody _self;
  final $Res Function(_ReviewCashExpenseBody) _then;

/// Create a copy of ReviewCashExpenseBody
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? version = null,Object? reasonCode = freezed,Object? reasonNote = freezed,}) {
  return _then(_ReviewCashExpenseBody(
version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,reasonCode: freezed == reasonCode ? _self.reasonCode : reasonCode // ignore: cast_nullable_to_non_nullable
as String?,reasonNote: freezed == reasonNote ? _self.reasonNote : reasonNote // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
