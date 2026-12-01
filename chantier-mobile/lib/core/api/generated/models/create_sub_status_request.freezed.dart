// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'create_sub_status_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CreateSubStatusRequest {

/// Statut système auquel le sous-statut se rattache.
 RequestStatus? get parentStatus; String get nameFr;/// `gray blue cyan teal green yellow orange red grape violet`.
 String get color; String? get nameAr;/// Ordre d'affichage (0 à 999).
 int? get sortOrder;
/// Create a copy of CreateSubStatusRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CreateSubStatusRequestCopyWith<CreateSubStatusRequest> get copyWith => _$CreateSubStatusRequestCopyWithImpl<CreateSubStatusRequest>(this as CreateSubStatusRequest, _$identity);

  /// Serializes this CreateSubStatusRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CreateSubStatusRequest&&(identical(other.parentStatus, parentStatus) || other.parentStatus == parentStatus)&&(identical(other.nameFr, nameFr) || other.nameFr == nameFr)&&(identical(other.color, color) || other.color == color)&&(identical(other.nameAr, nameAr) || other.nameAr == nameAr)&&(identical(other.sortOrder, sortOrder) || other.sortOrder == sortOrder));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,parentStatus,nameFr,color,nameAr,sortOrder);

@override
String toString() {
  return 'CreateSubStatusRequest(parentStatus: $parentStatus, nameFr: $nameFr, color: $color, nameAr: $nameAr, sortOrder: $sortOrder)';
}


}

/// @nodoc
abstract mixin class $CreateSubStatusRequestCopyWith<$Res>  {
  factory $CreateSubStatusRequestCopyWith(CreateSubStatusRequest value, $Res Function(CreateSubStatusRequest) _then) = _$CreateSubStatusRequestCopyWithImpl;
@useResult
$Res call({
 RequestStatus? parentStatus, String nameFr, String color, String? nameAr, int? sortOrder
});



}
/// @nodoc
class _$CreateSubStatusRequestCopyWithImpl<$Res>
    implements $CreateSubStatusRequestCopyWith<$Res> {
  _$CreateSubStatusRequestCopyWithImpl(this._self, this._then);

  final CreateSubStatusRequest _self;
  final $Res Function(CreateSubStatusRequest) _then;

/// Create a copy of CreateSubStatusRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? parentStatus = freezed,Object? nameFr = null,Object? color = null,Object? nameAr = freezed,Object? sortOrder = freezed,}) {
  return _then(_self.copyWith(
parentStatus: freezed == parentStatus ? _self.parentStatus : parentStatus // ignore: cast_nullable_to_non_nullable
as RequestStatus?,nameFr: null == nameFr ? _self.nameFr : nameFr // ignore: cast_nullable_to_non_nullable
as String,color: null == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as String,nameAr: freezed == nameAr ? _self.nameAr : nameAr // ignore: cast_nullable_to_non_nullable
as String?,sortOrder: freezed == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _CreateSubStatusRequest implements CreateSubStatusRequest {
  const _CreateSubStatusRequest({required this.parentStatus, required this.nameFr, required this.color, this.nameAr, this.sortOrder});
  factory _CreateSubStatusRequest.fromJson(Map<String, dynamic> json) => _$CreateSubStatusRequestFromJson(json);

/// Statut système auquel le sous-statut se rattache.
@override final  RequestStatus? parentStatus;
@override final  String nameFr;
/// `gray blue cyan teal green yellow orange red grape violet`.
@override final  String color;
@override final  String? nameAr;
/// Ordre d'affichage (0 à 999).
@override final  int? sortOrder;

/// Create a copy of CreateSubStatusRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CreateSubStatusRequestCopyWith<_CreateSubStatusRequest> get copyWith => __$CreateSubStatusRequestCopyWithImpl<_CreateSubStatusRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CreateSubStatusRequestToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CreateSubStatusRequest&&(identical(other.parentStatus, parentStatus) || other.parentStatus == parentStatus)&&(identical(other.nameFr, nameFr) || other.nameFr == nameFr)&&(identical(other.color, color) || other.color == color)&&(identical(other.nameAr, nameAr) || other.nameAr == nameAr)&&(identical(other.sortOrder, sortOrder) || other.sortOrder == sortOrder));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,parentStatus,nameFr,color,nameAr,sortOrder);

@override
String toString() {
  return 'CreateSubStatusRequest(parentStatus: $parentStatus, nameFr: $nameFr, color: $color, nameAr: $nameAr, sortOrder: $sortOrder)';
}


}

/// @nodoc
abstract mixin class _$CreateSubStatusRequestCopyWith<$Res> implements $CreateSubStatusRequestCopyWith<$Res> {
  factory _$CreateSubStatusRequestCopyWith(_CreateSubStatusRequest value, $Res Function(_CreateSubStatusRequest) _then) = __$CreateSubStatusRequestCopyWithImpl;
@override @useResult
$Res call({
 RequestStatus? parentStatus, String nameFr, String color, String? nameAr, int? sortOrder
});



}
/// @nodoc
class __$CreateSubStatusRequestCopyWithImpl<$Res>
    implements _$CreateSubStatusRequestCopyWith<$Res> {
  __$CreateSubStatusRequestCopyWithImpl(this._self, this._then);

  final _CreateSubStatusRequest _self;
  final $Res Function(_CreateSubStatusRequest) _then;

/// Create a copy of CreateSubStatusRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? parentStatus = freezed,Object? nameFr = null,Object? color = null,Object? nameAr = freezed,Object? sortOrder = freezed,}) {
  return _then(_CreateSubStatusRequest(
parentStatus: freezed == parentStatus ? _self.parentStatus : parentStatus // ignore: cast_nullable_to_non_nullable
as RequestStatus?,nameFr: null == nameFr ? _self.nameFr : nameFr // ignore: cast_nullable_to_non_nullable
as String,color: null == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as String,nameAr: freezed == nameAr ? _self.nameAr : nameAr // ignore: cast_nullable_to_non_nullable
as String?,sortOrder: freezed == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

// dart format on
