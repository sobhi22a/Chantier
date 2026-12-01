// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'user_credentials_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$UserCredentialsResponse {

 UserResponse get user; String get temporaryPassword;
/// Create a copy of UserCredentialsResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UserCredentialsResponseCopyWith<UserCredentialsResponse> get copyWith => _$UserCredentialsResponseCopyWithImpl<UserCredentialsResponse>(this as UserCredentialsResponse, _$identity);

  /// Serializes this UserCredentialsResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UserCredentialsResponse&&(identical(other.user, user) || other.user == user)&&(identical(other.temporaryPassword, temporaryPassword) || other.temporaryPassword == temporaryPassword));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,user,temporaryPassword);

@override
String toString() {
  return 'UserCredentialsResponse(user: $user, temporaryPassword: $temporaryPassword)';
}


}

/// @nodoc
abstract mixin class $UserCredentialsResponseCopyWith<$Res>  {
  factory $UserCredentialsResponseCopyWith(UserCredentialsResponse value, $Res Function(UserCredentialsResponse) _then) = _$UserCredentialsResponseCopyWithImpl;
@useResult
$Res call({
 UserResponse user, String temporaryPassword
});



}
/// @nodoc
class _$UserCredentialsResponseCopyWithImpl<$Res>
    implements $UserCredentialsResponseCopyWith<$Res> {
  _$UserCredentialsResponseCopyWithImpl(this._self, this._then);

  final UserCredentialsResponse _self;
  final $Res Function(UserCredentialsResponse) _then;

/// Create a copy of UserCredentialsResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? user = null,Object? temporaryPassword = null,}) {
  return _then(_self.copyWith(
user: null == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as UserResponse,temporaryPassword: null == temporaryPassword ? _self.temporaryPassword : temporaryPassword // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _UserCredentialsResponse implements UserCredentialsResponse {
  const _UserCredentialsResponse({required this.user, required this.temporaryPassword});
  factory _UserCredentialsResponse.fromJson(Map<String, dynamic> json) => _$UserCredentialsResponseFromJson(json);

@override final  UserResponse user;
@override final  String temporaryPassword;

/// Create a copy of UserCredentialsResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UserCredentialsResponseCopyWith<_UserCredentialsResponse> get copyWith => __$UserCredentialsResponseCopyWithImpl<_UserCredentialsResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UserCredentialsResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _UserCredentialsResponse&&(identical(other.user, user) || other.user == user)&&(identical(other.temporaryPassword, temporaryPassword) || other.temporaryPassword == temporaryPassword));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,user,temporaryPassword);

@override
String toString() {
  return 'UserCredentialsResponse(user: $user, temporaryPassword: $temporaryPassword)';
}


}

/// @nodoc
abstract mixin class _$UserCredentialsResponseCopyWith<$Res> implements $UserCredentialsResponseCopyWith<$Res> {
  factory _$UserCredentialsResponseCopyWith(_UserCredentialsResponse value, $Res Function(_UserCredentialsResponse) _then) = __$UserCredentialsResponseCopyWithImpl;
@override @useResult
$Res call({
 UserResponse user, String temporaryPassword
});



}
/// @nodoc
class __$UserCredentialsResponseCopyWithImpl<$Res>
    implements _$UserCredentialsResponseCopyWith<$Res> {
  __$UserCredentialsResponseCopyWithImpl(this._self, this._then);

  final _UserCredentialsResponse _self;
  final $Res Function(_UserCredentialsResponse) _then;

/// Create a copy of UserCredentialsResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? user = null,Object? temporaryPassword = null,}) {
  return _then(_UserCredentialsResponse(
user: null == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as UserResponse,temporaryPassword: null == temporaryPassword ? _self.temporaryPassword : temporaryPassword // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
