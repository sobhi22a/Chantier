// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'request_status_count.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$RequestStatusCount {

 RequestStatus get status; int get count;
/// Create a copy of RequestStatusCount
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RequestStatusCountCopyWith<RequestStatusCount> get copyWith => _$RequestStatusCountCopyWithImpl<RequestStatusCount>(this as RequestStatusCount, _$identity);

  /// Serializes this RequestStatusCount to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RequestStatusCount&&(identical(other.status, status) || other.status == status)&&(identical(other.count, count) || other.count == count));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,status,count);

@override
String toString() {
  return 'RequestStatusCount(status: $status, count: $count)';
}


}

/// @nodoc
abstract mixin class $RequestStatusCountCopyWith<$Res>  {
  factory $RequestStatusCountCopyWith(RequestStatusCount value, $Res Function(RequestStatusCount) _then) = _$RequestStatusCountCopyWithImpl;
@useResult
$Res call({
 RequestStatus status, int count
});



}
/// @nodoc
class _$RequestStatusCountCopyWithImpl<$Res>
    implements $RequestStatusCountCopyWith<$Res> {
  _$RequestStatusCountCopyWithImpl(this._self, this._then);

  final RequestStatusCount _self;
  final $Res Function(RequestStatusCount) _then;

/// Create a copy of RequestStatusCount
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? count = null,}) {
  return _then(_self.copyWith(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as RequestStatus,count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _RequestStatusCount implements RequestStatusCount {
  const _RequestStatusCount({required this.status, required this.count});
  factory _RequestStatusCount.fromJson(Map<String, dynamic> json) => _$RequestStatusCountFromJson(json);

@override final  RequestStatus status;
@override final  int count;

/// Create a copy of RequestStatusCount
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RequestStatusCountCopyWith<_RequestStatusCount> get copyWith => __$RequestStatusCountCopyWithImpl<_RequestStatusCount>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RequestStatusCountToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _RequestStatusCount&&(identical(other.status, status) || other.status == status)&&(identical(other.count, count) || other.count == count));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,status,count);

@override
String toString() {
  return 'RequestStatusCount(status: $status, count: $count)';
}


}

/// @nodoc
abstract mixin class _$RequestStatusCountCopyWith<$Res> implements $RequestStatusCountCopyWith<$Res> {
  factory _$RequestStatusCountCopyWith(_RequestStatusCount value, $Res Function(_RequestStatusCount) _then) = __$RequestStatusCountCopyWithImpl;
@override @useResult
$Res call({
 RequestStatus status, int count
});



}
/// @nodoc
class __$RequestStatusCountCopyWithImpl<$Res>
    implements _$RequestStatusCountCopyWith<$Res> {
  __$RequestStatusCountCopyWithImpl(this._self, this._then);

  final _RequestStatusCount _self;
  final $Res Function(_RequestStatusCount) _then;

/// Create a copy of RequestStatusCount
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? count = null,}) {
  return _then(_RequestStatusCount(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as RequestStatus,count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
