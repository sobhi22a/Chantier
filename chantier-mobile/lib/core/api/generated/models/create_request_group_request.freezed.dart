// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'create_request_group_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CreateRequestGroupRequest {

/// 1 à 30 lignes.
 List<RequestLineBody> get lines;/// Identifiant généré par le client : un renvoi avec le même `clientId` donne 200 et la même demande.
 String? get clientId;/// Heure de l'appareil à la saisie : information seulement.
 DateTime? get clientCreatedAt;/// Remarque générale de la demande (200 caractères au plus).
 String? get note;
/// Create a copy of CreateRequestGroupRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CreateRequestGroupRequestCopyWith<CreateRequestGroupRequest> get copyWith => _$CreateRequestGroupRequestCopyWithImpl<CreateRequestGroupRequest>(this as CreateRequestGroupRequest, _$identity);

  /// Serializes this CreateRequestGroupRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CreateRequestGroupRequest&&const DeepCollectionEquality().equals(other.lines, lines)&&(identical(other.clientId, clientId) || other.clientId == clientId)&&(identical(other.clientCreatedAt, clientCreatedAt) || other.clientCreatedAt == clientCreatedAt)&&(identical(other.note, note) || other.note == note));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(lines),clientId,clientCreatedAt,note);

@override
String toString() {
  return 'CreateRequestGroupRequest(lines: $lines, clientId: $clientId, clientCreatedAt: $clientCreatedAt, note: $note)';
}


}

/// @nodoc
abstract mixin class $CreateRequestGroupRequestCopyWith<$Res>  {
  factory $CreateRequestGroupRequestCopyWith(CreateRequestGroupRequest value, $Res Function(CreateRequestGroupRequest) _then) = _$CreateRequestGroupRequestCopyWithImpl;
@useResult
$Res call({
 List<RequestLineBody> lines, String? clientId, DateTime? clientCreatedAt, String? note
});



}
/// @nodoc
class _$CreateRequestGroupRequestCopyWithImpl<$Res>
    implements $CreateRequestGroupRequestCopyWith<$Res> {
  _$CreateRequestGroupRequestCopyWithImpl(this._self, this._then);

  final CreateRequestGroupRequest _self;
  final $Res Function(CreateRequestGroupRequest) _then;

/// Create a copy of CreateRequestGroupRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? lines = null,Object? clientId = freezed,Object? clientCreatedAt = freezed,Object? note = freezed,}) {
  return _then(_self.copyWith(
lines: null == lines ? _self.lines : lines // ignore: cast_nullable_to_non_nullable
as List<RequestLineBody>,clientId: freezed == clientId ? _self.clientId : clientId // ignore: cast_nullable_to_non_nullable
as String?,clientCreatedAt: freezed == clientCreatedAt ? _self.clientCreatedAt : clientCreatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _CreateRequestGroupRequest implements CreateRequestGroupRequest {
  const _CreateRequestGroupRequest({required final  List<RequestLineBody> lines, this.clientId, this.clientCreatedAt, this.note}): _lines = lines;
  factory _CreateRequestGroupRequest.fromJson(Map<String, dynamic> json) => _$CreateRequestGroupRequestFromJson(json);

/// 1 à 30 lignes.
 final  List<RequestLineBody> _lines;
/// 1 à 30 lignes.
@override List<RequestLineBody> get lines {
  if (_lines is EqualUnmodifiableListView) return _lines;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_lines);
}

/// Identifiant généré par le client : un renvoi avec le même `clientId` donne 200 et la même demande.
@override final  String? clientId;
/// Heure de l'appareil à la saisie : information seulement.
@override final  DateTime? clientCreatedAt;
/// Remarque générale de la demande (200 caractères au plus).
@override final  String? note;

/// Create a copy of CreateRequestGroupRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CreateRequestGroupRequestCopyWith<_CreateRequestGroupRequest> get copyWith => __$CreateRequestGroupRequestCopyWithImpl<_CreateRequestGroupRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CreateRequestGroupRequestToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CreateRequestGroupRequest&&const DeepCollectionEquality().equals(other._lines, _lines)&&(identical(other.clientId, clientId) || other.clientId == clientId)&&(identical(other.clientCreatedAt, clientCreatedAt) || other.clientCreatedAt == clientCreatedAt)&&(identical(other.note, note) || other.note == note));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_lines),clientId,clientCreatedAt,note);

@override
String toString() {
  return 'CreateRequestGroupRequest(lines: $lines, clientId: $clientId, clientCreatedAt: $clientCreatedAt, note: $note)';
}


}

/// @nodoc
abstract mixin class _$CreateRequestGroupRequestCopyWith<$Res> implements $CreateRequestGroupRequestCopyWith<$Res> {
  factory _$CreateRequestGroupRequestCopyWith(_CreateRequestGroupRequest value, $Res Function(_CreateRequestGroupRequest) _then) = __$CreateRequestGroupRequestCopyWithImpl;
@override @useResult
$Res call({
 List<RequestLineBody> lines, String? clientId, DateTime? clientCreatedAt, String? note
});



}
/// @nodoc
class __$CreateRequestGroupRequestCopyWithImpl<$Res>
    implements _$CreateRequestGroupRequestCopyWith<$Res> {
  __$CreateRequestGroupRequestCopyWithImpl(this._self, this._then);

  final _CreateRequestGroupRequest _self;
  final $Res Function(_CreateRequestGroupRequest) _then;

/// Create a copy of CreateRequestGroupRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? lines = null,Object? clientId = freezed,Object? clientCreatedAt = freezed,Object? note = freezed,}) {
  return _then(_CreateRequestGroupRequest(
lines: null == lines ? _self._lines : lines // ignore: cast_nullable_to_non_nullable
as List<RequestLineBody>,clientId: freezed == clientId ? _self.clientId : clientId // ignore: cast_nullable_to_non_nullable
as String?,clientCreatedAt: freezed == clientCreatedAt ? _self.clientCreatedAt : clientCreatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
