// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'payroll_generation_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PayrollGenerationResponse {

 int get createdCount; List<PayrollSkipped> get skipped;
/// Create a copy of PayrollGenerationResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PayrollGenerationResponseCopyWith<PayrollGenerationResponse> get copyWith => _$PayrollGenerationResponseCopyWithImpl<PayrollGenerationResponse>(this as PayrollGenerationResponse, _$identity);

  /// Serializes this PayrollGenerationResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PayrollGenerationResponse&&(identical(other.createdCount, createdCount) || other.createdCount == createdCount)&&const DeepCollectionEquality().equals(other.skipped, skipped));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,createdCount,const DeepCollectionEquality().hash(skipped));

@override
String toString() {
  return 'PayrollGenerationResponse(createdCount: $createdCount, skipped: $skipped)';
}


}

/// @nodoc
abstract mixin class $PayrollGenerationResponseCopyWith<$Res>  {
  factory $PayrollGenerationResponseCopyWith(PayrollGenerationResponse value, $Res Function(PayrollGenerationResponse) _then) = _$PayrollGenerationResponseCopyWithImpl;
@useResult
$Res call({
 int createdCount, List<PayrollSkipped> skipped
});



}
/// @nodoc
class _$PayrollGenerationResponseCopyWithImpl<$Res>
    implements $PayrollGenerationResponseCopyWith<$Res> {
  _$PayrollGenerationResponseCopyWithImpl(this._self, this._then);

  final PayrollGenerationResponse _self;
  final $Res Function(PayrollGenerationResponse) _then;

/// Create a copy of PayrollGenerationResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? createdCount = null,Object? skipped = null,}) {
  return _then(_self.copyWith(
createdCount: null == createdCount ? _self.createdCount : createdCount // ignore: cast_nullable_to_non_nullable
as int,skipped: null == skipped ? _self.skipped : skipped // ignore: cast_nullable_to_non_nullable
as List<PayrollSkipped>,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _PayrollGenerationResponse implements PayrollGenerationResponse {
  const _PayrollGenerationResponse({required this.createdCount, required final  List<PayrollSkipped> skipped}): _skipped = skipped;
  factory _PayrollGenerationResponse.fromJson(Map<String, dynamic> json) => _$PayrollGenerationResponseFromJson(json);

@override final  int createdCount;
 final  List<PayrollSkipped> _skipped;
@override List<PayrollSkipped> get skipped {
  if (_skipped is EqualUnmodifiableListView) return _skipped;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_skipped);
}


/// Create a copy of PayrollGenerationResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PayrollGenerationResponseCopyWith<_PayrollGenerationResponse> get copyWith => __$PayrollGenerationResponseCopyWithImpl<_PayrollGenerationResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PayrollGenerationResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PayrollGenerationResponse&&(identical(other.createdCount, createdCount) || other.createdCount == createdCount)&&const DeepCollectionEquality().equals(other._skipped, _skipped));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,createdCount,const DeepCollectionEquality().hash(_skipped));

@override
String toString() {
  return 'PayrollGenerationResponse(createdCount: $createdCount, skipped: $skipped)';
}


}

/// @nodoc
abstract mixin class _$PayrollGenerationResponseCopyWith<$Res> implements $PayrollGenerationResponseCopyWith<$Res> {
  factory _$PayrollGenerationResponseCopyWith(_PayrollGenerationResponse value, $Res Function(_PayrollGenerationResponse) _then) = __$PayrollGenerationResponseCopyWithImpl;
@override @useResult
$Res call({
 int createdCount, List<PayrollSkipped> skipped
});



}
/// @nodoc
class __$PayrollGenerationResponseCopyWithImpl<$Res>
    implements _$PayrollGenerationResponseCopyWith<$Res> {
  __$PayrollGenerationResponseCopyWithImpl(this._self, this._then);

  final _PayrollGenerationResponse _self;
  final $Res Function(_PayrollGenerationResponse) _then;

/// Create a copy of PayrollGenerationResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? createdCount = null,Object? skipped = null,}) {
  return _then(_PayrollGenerationResponse(
createdCount: null == createdCount ? _self.createdCount : createdCount // ignore: cast_nullable_to_non_nullable
as int,skipped: null == skipped ? _self._skipped : skipped // ignore: cast_nullable_to_non_nullable
as List<PayrollSkipped>,
  ));
}


}

// dart format on
