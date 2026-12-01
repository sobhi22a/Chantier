// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'request_status_catalog_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$RequestStatusCatalogResponse {

 List<RequestStatusSettingResponse> get statuses; List<RequestSubStatusResponse> get subStatuses;
/// Create a copy of RequestStatusCatalogResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RequestStatusCatalogResponseCopyWith<RequestStatusCatalogResponse> get copyWith => _$RequestStatusCatalogResponseCopyWithImpl<RequestStatusCatalogResponse>(this as RequestStatusCatalogResponse, _$identity);

  /// Serializes this RequestStatusCatalogResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RequestStatusCatalogResponse&&const DeepCollectionEquality().equals(other.statuses, statuses)&&const DeepCollectionEquality().equals(other.subStatuses, subStatuses));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(statuses),const DeepCollectionEquality().hash(subStatuses));

@override
String toString() {
  return 'RequestStatusCatalogResponse(statuses: $statuses, subStatuses: $subStatuses)';
}


}

/// @nodoc
abstract mixin class $RequestStatusCatalogResponseCopyWith<$Res>  {
  factory $RequestStatusCatalogResponseCopyWith(RequestStatusCatalogResponse value, $Res Function(RequestStatusCatalogResponse) _then) = _$RequestStatusCatalogResponseCopyWithImpl;
@useResult
$Res call({
 List<RequestStatusSettingResponse> statuses, List<RequestSubStatusResponse> subStatuses
});



}
/// @nodoc
class _$RequestStatusCatalogResponseCopyWithImpl<$Res>
    implements $RequestStatusCatalogResponseCopyWith<$Res> {
  _$RequestStatusCatalogResponseCopyWithImpl(this._self, this._then);

  final RequestStatusCatalogResponse _self;
  final $Res Function(RequestStatusCatalogResponse) _then;

/// Create a copy of RequestStatusCatalogResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? statuses = null,Object? subStatuses = null,}) {
  return _then(_self.copyWith(
statuses: null == statuses ? _self.statuses : statuses // ignore: cast_nullable_to_non_nullable
as List<RequestStatusSettingResponse>,subStatuses: null == subStatuses ? _self.subStatuses : subStatuses // ignore: cast_nullable_to_non_nullable
as List<RequestSubStatusResponse>,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _RequestStatusCatalogResponse implements RequestStatusCatalogResponse {
  const _RequestStatusCatalogResponse({required final  List<RequestStatusSettingResponse> statuses, required final  List<RequestSubStatusResponse> subStatuses}): _statuses = statuses,_subStatuses = subStatuses;
  factory _RequestStatusCatalogResponse.fromJson(Map<String, dynamic> json) => _$RequestStatusCatalogResponseFromJson(json);

 final  List<RequestStatusSettingResponse> _statuses;
@override List<RequestStatusSettingResponse> get statuses {
  if (_statuses is EqualUnmodifiableListView) return _statuses;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_statuses);
}

 final  List<RequestSubStatusResponse> _subStatuses;
@override List<RequestSubStatusResponse> get subStatuses {
  if (_subStatuses is EqualUnmodifiableListView) return _subStatuses;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_subStatuses);
}


/// Create a copy of RequestStatusCatalogResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RequestStatusCatalogResponseCopyWith<_RequestStatusCatalogResponse> get copyWith => __$RequestStatusCatalogResponseCopyWithImpl<_RequestStatusCatalogResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RequestStatusCatalogResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _RequestStatusCatalogResponse&&const DeepCollectionEquality().equals(other._statuses, _statuses)&&const DeepCollectionEquality().equals(other._subStatuses, _subStatuses));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_statuses),const DeepCollectionEquality().hash(_subStatuses));

@override
String toString() {
  return 'RequestStatusCatalogResponse(statuses: $statuses, subStatuses: $subStatuses)';
}


}

/// @nodoc
abstract mixin class _$RequestStatusCatalogResponseCopyWith<$Res> implements $RequestStatusCatalogResponseCopyWith<$Res> {
  factory _$RequestStatusCatalogResponseCopyWith(_RequestStatusCatalogResponse value, $Res Function(_RequestStatusCatalogResponse) _then) = __$RequestStatusCatalogResponseCopyWithImpl;
@override @useResult
$Res call({
 List<RequestStatusSettingResponse> statuses, List<RequestSubStatusResponse> subStatuses
});



}
/// @nodoc
class __$RequestStatusCatalogResponseCopyWithImpl<$Res>
    implements _$RequestStatusCatalogResponseCopyWith<$Res> {
  __$RequestStatusCatalogResponseCopyWithImpl(this._self, this._then);

  final _RequestStatusCatalogResponse _self;
  final $Res Function(_RequestStatusCatalogResponse) _then;

/// Create a copy of RequestStatusCatalogResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? statuses = null,Object? subStatuses = null,}) {
  return _then(_RequestStatusCatalogResponse(
statuses: null == statuses ? _self._statuses : statuses // ignore: cast_nullable_to_non_nullable
as List<RequestStatusSettingResponse>,subStatuses: null == subStatuses ? _self._subStatuses : subStatuses // ignore: cast_nullable_to_non_nullable
as List<RequestSubStatusResponse>,
  ));
}


}

// dart format on
