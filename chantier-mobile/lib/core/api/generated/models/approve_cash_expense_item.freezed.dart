// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'approve_cash_expense_item.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ApproveCashExpenseItem {

 String get expenseId; String get version;
/// Create a copy of ApproveCashExpenseItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ApproveCashExpenseItemCopyWith<ApproveCashExpenseItem> get copyWith => _$ApproveCashExpenseItemCopyWithImpl<ApproveCashExpenseItem>(this as ApproveCashExpenseItem, _$identity);

  /// Serializes this ApproveCashExpenseItem to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ApproveCashExpenseItem&&(identical(other.expenseId, expenseId) || other.expenseId == expenseId)&&(identical(other.version, version) || other.version == version));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,expenseId,version);

@override
String toString() {
  return 'ApproveCashExpenseItem(expenseId: $expenseId, version: $version)';
}


}

/// @nodoc
abstract mixin class $ApproveCashExpenseItemCopyWith<$Res>  {
  factory $ApproveCashExpenseItemCopyWith(ApproveCashExpenseItem value, $Res Function(ApproveCashExpenseItem) _then) = _$ApproveCashExpenseItemCopyWithImpl;
@useResult
$Res call({
 String expenseId, String version
});



}
/// @nodoc
class _$ApproveCashExpenseItemCopyWithImpl<$Res>
    implements $ApproveCashExpenseItemCopyWith<$Res> {
  _$ApproveCashExpenseItemCopyWithImpl(this._self, this._then);

  final ApproveCashExpenseItem _self;
  final $Res Function(ApproveCashExpenseItem) _then;

/// Create a copy of ApproveCashExpenseItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? expenseId = null,Object? version = null,}) {
  return _then(_self.copyWith(
expenseId: null == expenseId ? _self.expenseId : expenseId // ignore: cast_nullable_to_non_nullable
as String,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _ApproveCashExpenseItem implements ApproveCashExpenseItem {
  const _ApproveCashExpenseItem({required this.expenseId, required this.version});
  factory _ApproveCashExpenseItem.fromJson(Map<String, dynamic> json) => _$ApproveCashExpenseItemFromJson(json);

@override final  String expenseId;
@override final  String version;

/// Create a copy of ApproveCashExpenseItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ApproveCashExpenseItemCopyWith<_ApproveCashExpenseItem> get copyWith => __$ApproveCashExpenseItemCopyWithImpl<_ApproveCashExpenseItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ApproveCashExpenseItemToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ApproveCashExpenseItem&&(identical(other.expenseId, expenseId) || other.expenseId == expenseId)&&(identical(other.version, version) || other.version == version));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,expenseId,version);

@override
String toString() {
  return 'ApproveCashExpenseItem(expenseId: $expenseId, version: $version)';
}


}

/// @nodoc
abstract mixin class _$ApproveCashExpenseItemCopyWith<$Res> implements $ApproveCashExpenseItemCopyWith<$Res> {
  factory _$ApproveCashExpenseItemCopyWith(_ApproveCashExpenseItem value, $Res Function(_ApproveCashExpenseItem) _then) = __$ApproveCashExpenseItemCopyWithImpl;
@override @useResult
$Res call({
 String expenseId, String version
});



}
/// @nodoc
class __$ApproveCashExpenseItemCopyWithImpl<$Res>
    implements _$ApproveCashExpenseItemCopyWith<$Res> {
  __$ApproveCashExpenseItemCopyWithImpl(this._self, this._then);

  final _ApproveCashExpenseItem _self;
  final $Res Function(_ApproveCashExpenseItem) _then;

/// Create a copy of ApproveCashExpenseItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? expenseId = null,Object? version = null,}) {
  return _then(_ApproveCashExpenseItem(
expenseId: null == expenseId ? _self.expenseId : expenseId // ignore: cast_nullable_to_non_nullable
as String,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
