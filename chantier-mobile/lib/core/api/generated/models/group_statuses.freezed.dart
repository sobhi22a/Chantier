// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'group_statuses.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$GroupStatuses {

/// Statut d'une demande de materiaux : calcule et change par le serveur seulement (le client ne fixe jamais un statut).
 Status2 get status; int get count;
/// Create a copy of GroupStatuses
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GroupStatusesCopyWith<GroupStatuses> get copyWith => _$GroupStatusesCopyWithImpl<GroupStatuses>(this as GroupStatuses, _$identity);

  /// Serializes this GroupStatuses to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GroupStatuses&&(identical(other.status, status) || other.status == status)&&(identical(other.count, count) || other.count == count));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,status,count);

@override
String toString() {
  return 'GroupStatuses(status: $status, count: $count)';
}


}

/// @nodoc
abstract mixin class $GroupStatusesCopyWith<$Res>  {
  factory $GroupStatusesCopyWith(GroupStatuses value, $Res Function(GroupStatuses) _then) = _$GroupStatusesCopyWithImpl;
@useResult
$Res call({
 Status2 status, int count
});



}
/// @nodoc
class _$GroupStatusesCopyWithImpl<$Res>
    implements $GroupStatusesCopyWith<$Res> {
  _$GroupStatusesCopyWithImpl(this._self, this._then);

  final GroupStatuses _self;
  final $Res Function(GroupStatuses) _then;

/// Create a copy of GroupStatuses
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? count = null,}) {
  return _then(_self.copyWith(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as Status2,count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _GroupStatuses implements GroupStatuses {
  const _GroupStatuses({required this.status, required this.count});
  factory _GroupStatuses.fromJson(Map<String, dynamic> json) => _$GroupStatusesFromJson(json);

/// Statut d'une demande de materiaux : calcule et change par le serveur seulement (le client ne fixe jamais un statut).
@override final  Status2 status;
@override final  int count;

/// Create a copy of GroupStatuses
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GroupStatusesCopyWith<_GroupStatuses> get copyWith => __$GroupStatusesCopyWithImpl<_GroupStatuses>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GroupStatusesToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _GroupStatuses&&(identical(other.status, status) || other.status == status)&&(identical(other.count, count) || other.count == count));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,status,count);

@override
String toString() {
  return 'GroupStatuses(status: $status, count: $count)';
}


}

/// @nodoc
abstract mixin class _$GroupStatusesCopyWith<$Res> implements $GroupStatusesCopyWith<$Res> {
  factory _$GroupStatusesCopyWith(_GroupStatuses value, $Res Function(_GroupStatuses) _then) = __$GroupStatusesCopyWithImpl;
@override @useResult
$Res call({
 Status2 status, int count
});



}
/// @nodoc
class __$GroupStatusesCopyWithImpl<$Res>
    implements _$GroupStatusesCopyWith<$Res> {
  __$GroupStatusesCopyWithImpl(this._self, this._then);

  final _GroupStatuses _self;
  final $Res Function(_GroupStatuses) _then;

/// Create a copy of GroupStatuses
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? count = null,}) {
  return _then(_GroupStatuses(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as Status2,count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
