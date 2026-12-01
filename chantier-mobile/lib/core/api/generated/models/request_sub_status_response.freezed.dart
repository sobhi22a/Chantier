// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'request_sub_status_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$RequestSubStatusResponse {

 String get id; RequestStatus get parentStatus; String get nameFr; String get color; int get sortOrder; bool get isActive; String get version; String? get nameAr;
/// Create a copy of RequestSubStatusResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RequestSubStatusResponseCopyWith<RequestSubStatusResponse> get copyWith => _$RequestSubStatusResponseCopyWithImpl<RequestSubStatusResponse>(this as RequestSubStatusResponse, _$identity);

  /// Serializes this RequestSubStatusResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RequestSubStatusResponse&&(identical(other.id, id) || other.id == id)&&(identical(other.parentStatus, parentStatus) || other.parentStatus == parentStatus)&&(identical(other.nameFr, nameFr) || other.nameFr == nameFr)&&(identical(other.color, color) || other.color == color)&&(identical(other.sortOrder, sortOrder) || other.sortOrder == sortOrder)&&(identical(other.isActive, isActive) || other.isActive == isActive)&&(identical(other.version, version) || other.version == version)&&(identical(other.nameAr, nameAr) || other.nameAr == nameAr));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,parentStatus,nameFr,color,sortOrder,isActive,version,nameAr);

@override
String toString() {
  return 'RequestSubStatusResponse(id: $id, parentStatus: $parentStatus, nameFr: $nameFr, color: $color, sortOrder: $sortOrder, isActive: $isActive, version: $version, nameAr: $nameAr)';
}


}

/// @nodoc
abstract mixin class $RequestSubStatusResponseCopyWith<$Res>  {
  factory $RequestSubStatusResponseCopyWith(RequestSubStatusResponse value, $Res Function(RequestSubStatusResponse) _then) = _$RequestSubStatusResponseCopyWithImpl;
@useResult
$Res call({
 String id, RequestStatus parentStatus, String nameFr, String color, int sortOrder, bool isActive, String version, String? nameAr
});



}
/// @nodoc
class _$RequestSubStatusResponseCopyWithImpl<$Res>
    implements $RequestSubStatusResponseCopyWith<$Res> {
  _$RequestSubStatusResponseCopyWithImpl(this._self, this._then);

  final RequestSubStatusResponse _self;
  final $Res Function(RequestSubStatusResponse) _then;

/// Create a copy of RequestSubStatusResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? parentStatus = null,Object? nameFr = null,Object? color = null,Object? sortOrder = null,Object? isActive = null,Object? version = null,Object? nameAr = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,parentStatus: null == parentStatus ? _self.parentStatus : parentStatus // ignore: cast_nullable_to_non_nullable
as RequestStatus,nameFr: null == nameFr ? _self.nameFr : nameFr // ignore: cast_nullable_to_non_nullable
as String,color: null == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as String,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,nameAr: freezed == nameAr ? _self.nameAr : nameAr // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _RequestSubStatusResponse implements RequestSubStatusResponse {
  const _RequestSubStatusResponse({required this.id, required this.parentStatus, required this.nameFr, required this.color, required this.sortOrder, required this.isActive, required this.version, this.nameAr});
  factory _RequestSubStatusResponse.fromJson(Map<String, dynamic> json) => _$RequestSubStatusResponseFromJson(json);

@override final  String id;
@override final  RequestStatus parentStatus;
@override final  String nameFr;
@override final  String color;
@override final  int sortOrder;
@override final  bool isActive;
@override final  String version;
@override final  String? nameAr;

/// Create a copy of RequestSubStatusResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RequestSubStatusResponseCopyWith<_RequestSubStatusResponse> get copyWith => __$RequestSubStatusResponseCopyWithImpl<_RequestSubStatusResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RequestSubStatusResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _RequestSubStatusResponse&&(identical(other.id, id) || other.id == id)&&(identical(other.parentStatus, parentStatus) || other.parentStatus == parentStatus)&&(identical(other.nameFr, nameFr) || other.nameFr == nameFr)&&(identical(other.color, color) || other.color == color)&&(identical(other.sortOrder, sortOrder) || other.sortOrder == sortOrder)&&(identical(other.isActive, isActive) || other.isActive == isActive)&&(identical(other.version, version) || other.version == version)&&(identical(other.nameAr, nameAr) || other.nameAr == nameAr));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,parentStatus,nameFr,color,sortOrder,isActive,version,nameAr);

@override
String toString() {
  return 'RequestSubStatusResponse(id: $id, parentStatus: $parentStatus, nameFr: $nameFr, color: $color, sortOrder: $sortOrder, isActive: $isActive, version: $version, nameAr: $nameAr)';
}


}

/// @nodoc
abstract mixin class _$RequestSubStatusResponseCopyWith<$Res> implements $RequestSubStatusResponseCopyWith<$Res> {
  factory _$RequestSubStatusResponseCopyWith(_RequestSubStatusResponse value, $Res Function(_RequestSubStatusResponse) _then) = __$RequestSubStatusResponseCopyWithImpl;
@override @useResult
$Res call({
 String id, RequestStatus parentStatus, String nameFr, String color, int sortOrder, bool isActive, String version, String? nameAr
});



}
/// @nodoc
class __$RequestSubStatusResponseCopyWithImpl<$Res>
    implements _$RequestSubStatusResponseCopyWith<$Res> {
  __$RequestSubStatusResponseCopyWithImpl(this._self, this._then);

  final _RequestSubStatusResponse _self;
  final $Res Function(_RequestSubStatusResponse) _then;

/// Create a copy of RequestSubStatusResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? parentStatus = null,Object? nameFr = null,Object? color = null,Object? sortOrder = null,Object? isActive = null,Object? version = null,Object? nameAr = freezed,}) {
  return _then(_RequestSubStatusResponse(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,parentStatus: null == parentStatus ? _self.parentStatus : parentStatus // ignore: cast_nullable_to_non_nullable
as RequestStatus,nameFr: null == nameFr ? _self.nameFr : nameFr // ignore: cast_nullable_to_non_nullable
as String,color: null == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as String,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,nameAr: freezed == nameAr ? _self.nameAr : nameAr // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
