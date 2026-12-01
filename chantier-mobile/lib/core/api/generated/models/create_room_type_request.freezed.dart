// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'create_room_type_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CreateRoomTypeRequest {

/// Nom en français.
 String get nameFr;/// Nom en arabe (facultatif).
 String? get nameAr;
/// Create a copy of CreateRoomTypeRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CreateRoomTypeRequestCopyWith<CreateRoomTypeRequest> get copyWith => _$CreateRoomTypeRequestCopyWithImpl<CreateRoomTypeRequest>(this as CreateRoomTypeRequest, _$identity);

  /// Serializes this CreateRoomTypeRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CreateRoomTypeRequest&&(identical(other.nameFr, nameFr) || other.nameFr == nameFr)&&(identical(other.nameAr, nameAr) || other.nameAr == nameAr));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,nameFr,nameAr);

@override
String toString() {
  return 'CreateRoomTypeRequest(nameFr: $nameFr, nameAr: $nameAr)';
}


}

/// @nodoc
abstract mixin class $CreateRoomTypeRequestCopyWith<$Res>  {
  factory $CreateRoomTypeRequestCopyWith(CreateRoomTypeRequest value, $Res Function(CreateRoomTypeRequest) _then) = _$CreateRoomTypeRequestCopyWithImpl;
@useResult
$Res call({
 String nameFr, String? nameAr
});



}
/// @nodoc
class _$CreateRoomTypeRequestCopyWithImpl<$Res>
    implements $CreateRoomTypeRequestCopyWith<$Res> {
  _$CreateRoomTypeRequestCopyWithImpl(this._self, this._then);

  final CreateRoomTypeRequest _self;
  final $Res Function(CreateRoomTypeRequest) _then;

/// Create a copy of CreateRoomTypeRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? nameFr = null,Object? nameAr = freezed,}) {
  return _then(_self.copyWith(
nameFr: null == nameFr ? _self.nameFr : nameFr // ignore: cast_nullable_to_non_nullable
as String,nameAr: freezed == nameAr ? _self.nameAr : nameAr // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _CreateRoomTypeRequest implements CreateRoomTypeRequest {
  const _CreateRoomTypeRequest({required this.nameFr, this.nameAr});
  factory _CreateRoomTypeRequest.fromJson(Map<String, dynamic> json) => _$CreateRoomTypeRequestFromJson(json);

/// Nom en français.
@override final  String nameFr;
/// Nom en arabe (facultatif).
@override final  String? nameAr;

/// Create a copy of CreateRoomTypeRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CreateRoomTypeRequestCopyWith<_CreateRoomTypeRequest> get copyWith => __$CreateRoomTypeRequestCopyWithImpl<_CreateRoomTypeRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CreateRoomTypeRequestToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CreateRoomTypeRequest&&(identical(other.nameFr, nameFr) || other.nameFr == nameFr)&&(identical(other.nameAr, nameAr) || other.nameAr == nameAr));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,nameFr,nameAr);

@override
String toString() {
  return 'CreateRoomTypeRequest(nameFr: $nameFr, nameAr: $nameAr)';
}


}

/// @nodoc
abstract mixin class _$CreateRoomTypeRequestCopyWith<$Res> implements $CreateRoomTypeRequestCopyWith<$Res> {
  factory _$CreateRoomTypeRequestCopyWith(_CreateRoomTypeRequest value, $Res Function(_CreateRoomTypeRequest) _then) = __$CreateRoomTypeRequestCopyWithImpl;
@override @useResult
$Res call({
 String nameFr, String? nameAr
});



}
/// @nodoc
class __$CreateRoomTypeRequestCopyWithImpl<$Res>
    implements _$CreateRoomTypeRequestCopyWith<$Res> {
  __$CreateRoomTypeRequestCopyWithImpl(this._self, this._then);

  final _CreateRoomTypeRequest _self;
  final $Res Function(_CreateRoomTypeRequest) _then;

/// Create a copy of CreateRoomTypeRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? nameFr = null,Object? nameAr = freezed,}) {
  return _then(_CreateRoomTypeRequest(
nameFr: null == nameFr ? _self.nameFr : nameFr // ignore: cast_nullable_to_non_nullable
as String,nameAr: freezed == nameAr ? _self.nameAr : nameAr // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
