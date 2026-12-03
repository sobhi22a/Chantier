// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'resubmit_cash_expense_body.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ResubmitCashExpenseBody {

 String? get reply;
/// Create a copy of ResubmitCashExpenseBody
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ResubmitCashExpenseBodyCopyWith<ResubmitCashExpenseBody> get copyWith => _$ResubmitCashExpenseBodyCopyWithImpl<ResubmitCashExpenseBody>(this as ResubmitCashExpenseBody, _$identity);

  /// Serializes this ResubmitCashExpenseBody to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ResubmitCashExpenseBody&&(identical(other.reply, reply) || other.reply == reply));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,reply);

@override
String toString() {
  return 'ResubmitCashExpenseBody(reply: $reply)';
}


}

/// @nodoc
abstract mixin class $ResubmitCashExpenseBodyCopyWith<$Res>  {
  factory $ResubmitCashExpenseBodyCopyWith(ResubmitCashExpenseBody value, $Res Function(ResubmitCashExpenseBody) _then) = _$ResubmitCashExpenseBodyCopyWithImpl;
@useResult
$Res call({
 String? reply
});



}
/// @nodoc
class _$ResubmitCashExpenseBodyCopyWithImpl<$Res>
    implements $ResubmitCashExpenseBodyCopyWith<$Res> {
  _$ResubmitCashExpenseBodyCopyWithImpl(this._self, this._then);

  final ResubmitCashExpenseBody _self;
  final $Res Function(ResubmitCashExpenseBody) _then;

/// Create a copy of ResubmitCashExpenseBody
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? reply = freezed,}) {
  return _then(_self.copyWith(
reply: freezed == reply ? _self.reply : reply // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _ResubmitCashExpenseBody implements ResubmitCashExpenseBody {
  const _ResubmitCashExpenseBody({this.reply});
  factory _ResubmitCashExpenseBody.fromJson(Map<String, dynamic> json) => _$ResubmitCashExpenseBodyFromJson(json);

@override final  String? reply;

/// Create a copy of ResubmitCashExpenseBody
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ResubmitCashExpenseBodyCopyWith<_ResubmitCashExpenseBody> get copyWith => __$ResubmitCashExpenseBodyCopyWithImpl<_ResubmitCashExpenseBody>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ResubmitCashExpenseBodyToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ResubmitCashExpenseBody&&(identical(other.reply, reply) || other.reply == reply));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,reply);

@override
String toString() {
  return 'ResubmitCashExpenseBody(reply: $reply)';
}


}

/// @nodoc
abstract mixin class _$ResubmitCashExpenseBodyCopyWith<$Res> implements $ResubmitCashExpenseBodyCopyWith<$Res> {
  factory _$ResubmitCashExpenseBodyCopyWith(_ResubmitCashExpenseBody value, $Res Function(_ResubmitCashExpenseBody) _then) = __$ResubmitCashExpenseBodyCopyWithImpl;
@override @useResult
$Res call({
 String? reply
});



}
/// @nodoc
class __$ResubmitCashExpenseBodyCopyWithImpl<$Res>
    implements _$ResubmitCashExpenseBodyCopyWith<$Res> {
  __$ResubmitCashExpenseBodyCopyWithImpl(this._self, this._then);

  final _ResubmitCashExpenseBody _self;
  final $Res Function(_ResubmitCashExpenseBody) _then;

/// Create a copy of ResubmitCashExpenseBody
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? reply = freezed,}) {
  return _then(_ResubmitCashExpenseBody(
reply: freezed == reply ? _self.reply : reply // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
