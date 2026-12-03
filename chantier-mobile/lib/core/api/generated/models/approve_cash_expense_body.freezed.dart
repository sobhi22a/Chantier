// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'approve_cash_expense_body.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ApproveCashExpenseBody {

/// Version de la dépense lue.
 String get version;
/// Create a copy of ApproveCashExpenseBody
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ApproveCashExpenseBodyCopyWith<ApproveCashExpenseBody> get copyWith => _$ApproveCashExpenseBodyCopyWithImpl<ApproveCashExpenseBody>(this as ApproveCashExpenseBody, _$identity);

  /// Serializes this ApproveCashExpenseBody to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ApproveCashExpenseBody&&(identical(other.version, version) || other.version == version));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,version);

@override
String toString() {
  return 'ApproveCashExpenseBody(version: $version)';
}


}

/// @nodoc
abstract mixin class $ApproveCashExpenseBodyCopyWith<$Res>  {
  factory $ApproveCashExpenseBodyCopyWith(ApproveCashExpenseBody value, $Res Function(ApproveCashExpenseBody) _then) = _$ApproveCashExpenseBodyCopyWithImpl;
@useResult
$Res call({
 String version
});



}
/// @nodoc
class _$ApproveCashExpenseBodyCopyWithImpl<$Res>
    implements $ApproveCashExpenseBodyCopyWith<$Res> {
  _$ApproveCashExpenseBodyCopyWithImpl(this._self, this._then);

  final ApproveCashExpenseBody _self;
  final $Res Function(ApproveCashExpenseBody) _then;

/// Create a copy of ApproveCashExpenseBody
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? version = null,}) {
  return _then(_self.copyWith(
version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _ApproveCashExpenseBody implements ApproveCashExpenseBody {
  const _ApproveCashExpenseBody({required this.version});
  factory _ApproveCashExpenseBody.fromJson(Map<String, dynamic> json) => _$ApproveCashExpenseBodyFromJson(json);

/// Version de la dépense lue.
@override final  String version;

/// Create a copy of ApproveCashExpenseBody
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ApproveCashExpenseBodyCopyWith<_ApproveCashExpenseBody> get copyWith => __$ApproveCashExpenseBodyCopyWithImpl<_ApproveCashExpenseBody>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ApproveCashExpenseBodyToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ApproveCashExpenseBody&&(identical(other.version, version) || other.version == version));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,version);

@override
String toString() {
  return 'ApproveCashExpenseBody(version: $version)';
}


}

/// @nodoc
abstract mixin class _$ApproveCashExpenseBodyCopyWith<$Res> implements $ApproveCashExpenseBodyCopyWith<$Res> {
  factory _$ApproveCashExpenseBodyCopyWith(_ApproveCashExpenseBody value, $Res Function(_ApproveCashExpenseBody) _then) = __$ApproveCashExpenseBodyCopyWithImpl;
@override @useResult
$Res call({
 String version
});



}
/// @nodoc
class __$ApproveCashExpenseBodyCopyWithImpl<$Res>
    implements _$ApproveCashExpenseBodyCopyWith<$Res> {
  __$ApproveCashExpenseBodyCopyWithImpl(this._self, this._then);

  final _ApproveCashExpenseBody _self;
  final $Res Function(_ApproveCashExpenseBody) _then;

/// Create a copy of ApproveCashExpenseBody
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? version = null,}) {
  return _then(_ApproveCashExpenseBody(
version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
