// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'cash_photo_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CashPhotoResponse {

 String get id; String? get clientId; String get expenseId; String get cashBoxId; String get siteId; DateTime get takenAt; String get contentType; int get sizeBytes; PhotoContentStatus get contentStatus; String get version; DateTime get createdAt;
/// Create a copy of CashPhotoResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CashPhotoResponseCopyWith<CashPhotoResponse> get copyWith => _$CashPhotoResponseCopyWithImpl<CashPhotoResponse>(this as CashPhotoResponse, _$identity);

  /// Serializes this CashPhotoResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CashPhotoResponse&&(identical(other.id, id) || other.id == id)&&(identical(other.clientId, clientId) || other.clientId == clientId)&&(identical(other.expenseId, expenseId) || other.expenseId == expenseId)&&(identical(other.cashBoxId, cashBoxId) || other.cashBoxId == cashBoxId)&&(identical(other.siteId, siteId) || other.siteId == siteId)&&(identical(other.takenAt, takenAt) || other.takenAt == takenAt)&&(identical(other.contentType, contentType) || other.contentType == contentType)&&(identical(other.sizeBytes, sizeBytes) || other.sizeBytes == sizeBytes)&&(identical(other.contentStatus, contentStatus) || other.contentStatus == contentStatus)&&(identical(other.version, version) || other.version == version)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,clientId,expenseId,cashBoxId,siteId,takenAt,contentType,sizeBytes,contentStatus,version,createdAt);

@override
String toString() {
  return 'CashPhotoResponse(id: $id, clientId: $clientId, expenseId: $expenseId, cashBoxId: $cashBoxId, siteId: $siteId, takenAt: $takenAt, contentType: $contentType, sizeBytes: $sizeBytes, contentStatus: $contentStatus, version: $version, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class $CashPhotoResponseCopyWith<$Res>  {
  factory $CashPhotoResponseCopyWith(CashPhotoResponse value, $Res Function(CashPhotoResponse) _then) = _$CashPhotoResponseCopyWithImpl;
@useResult
$Res call({
 String id, String? clientId, String expenseId, String cashBoxId, String siteId, DateTime takenAt, String contentType, int sizeBytes, PhotoContentStatus contentStatus, String version, DateTime createdAt
});



}
/// @nodoc
class _$CashPhotoResponseCopyWithImpl<$Res>
    implements $CashPhotoResponseCopyWith<$Res> {
  _$CashPhotoResponseCopyWithImpl(this._self, this._then);

  final CashPhotoResponse _self;
  final $Res Function(CashPhotoResponse) _then;

/// Create a copy of CashPhotoResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? clientId = freezed,Object? expenseId = null,Object? cashBoxId = null,Object? siteId = null,Object? takenAt = null,Object? contentType = null,Object? sizeBytes = null,Object? contentStatus = null,Object? version = null,Object? createdAt = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,clientId: freezed == clientId ? _self.clientId : clientId // ignore: cast_nullable_to_non_nullable
as String?,expenseId: null == expenseId ? _self.expenseId : expenseId // ignore: cast_nullable_to_non_nullable
as String,cashBoxId: null == cashBoxId ? _self.cashBoxId : cashBoxId // ignore: cast_nullable_to_non_nullable
as String,siteId: null == siteId ? _self.siteId : siteId // ignore: cast_nullable_to_non_nullable
as String,takenAt: null == takenAt ? _self.takenAt : takenAt // ignore: cast_nullable_to_non_nullable
as DateTime,contentType: null == contentType ? _self.contentType : contentType // ignore: cast_nullable_to_non_nullable
as String,sizeBytes: null == sizeBytes ? _self.sizeBytes : sizeBytes // ignore: cast_nullable_to_non_nullable
as int,contentStatus: null == contentStatus ? _self.contentStatus : contentStatus // ignore: cast_nullable_to_non_nullable
as PhotoContentStatus,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _CashPhotoResponse implements CashPhotoResponse {
  const _CashPhotoResponse({required this.id, required this.clientId, required this.expenseId, required this.cashBoxId, required this.siteId, required this.takenAt, required this.contentType, required this.sizeBytes, required this.contentStatus, required this.version, required this.createdAt});
  factory _CashPhotoResponse.fromJson(Map<String, dynamic> json) => _$CashPhotoResponseFromJson(json);

@override final  String id;
@override final  String? clientId;
@override final  String expenseId;
@override final  String cashBoxId;
@override final  String siteId;
@override final  DateTime takenAt;
@override final  String contentType;
@override final  int sizeBytes;
@override final  PhotoContentStatus contentStatus;
@override final  String version;
@override final  DateTime createdAt;

/// Create a copy of CashPhotoResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CashPhotoResponseCopyWith<_CashPhotoResponse> get copyWith => __$CashPhotoResponseCopyWithImpl<_CashPhotoResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CashPhotoResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CashPhotoResponse&&(identical(other.id, id) || other.id == id)&&(identical(other.clientId, clientId) || other.clientId == clientId)&&(identical(other.expenseId, expenseId) || other.expenseId == expenseId)&&(identical(other.cashBoxId, cashBoxId) || other.cashBoxId == cashBoxId)&&(identical(other.siteId, siteId) || other.siteId == siteId)&&(identical(other.takenAt, takenAt) || other.takenAt == takenAt)&&(identical(other.contentType, contentType) || other.contentType == contentType)&&(identical(other.sizeBytes, sizeBytes) || other.sizeBytes == sizeBytes)&&(identical(other.contentStatus, contentStatus) || other.contentStatus == contentStatus)&&(identical(other.version, version) || other.version == version)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,clientId,expenseId,cashBoxId,siteId,takenAt,contentType,sizeBytes,contentStatus,version,createdAt);

@override
String toString() {
  return 'CashPhotoResponse(id: $id, clientId: $clientId, expenseId: $expenseId, cashBoxId: $cashBoxId, siteId: $siteId, takenAt: $takenAt, contentType: $contentType, sizeBytes: $sizeBytes, contentStatus: $contentStatus, version: $version, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$CashPhotoResponseCopyWith<$Res> implements $CashPhotoResponseCopyWith<$Res> {
  factory _$CashPhotoResponseCopyWith(_CashPhotoResponse value, $Res Function(_CashPhotoResponse) _then) = __$CashPhotoResponseCopyWithImpl;
@override @useResult
$Res call({
 String id, String? clientId, String expenseId, String cashBoxId, String siteId, DateTime takenAt, String contentType, int sizeBytes, PhotoContentStatus contentStatus, String version, DateTime createdAt
});



}
/// @nodoc
class __$CashPhotoResponseCopyWithImpl<$Res>
    implements _$CashPhotoResponseCopyWith<$Res> {
  __$CashPhotoResponseCopyWithImpl(this._self, this._then);

  final _CashPhotoResponse _self;
  final $Res Function(_CashPhotoResponse) _then;

/// Create a copy of CashPhotoResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? clientId = freezed,Object? expenseId = null,Object? cashBoxId = null,Object? siteId = null,Object? takenAt = null,Object? contentType = null,Object? sizeBytes = null,Object? contentStatus = null,Object? version = null,Object? createdAt = null,}) {
  return _then(_CashPhotoResponse(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,clientId: freezed == clientId ? _self.clientId : clientId // ignore: cast_nullable_to_non_nullable
as String?,expenseId: null == expenseId ? _self.expenseId : expenseId // ignore: cast_nullable_to_non_nullable
as String,cashBoxId: null == cashBoxId ? _self.cashBoxId : cashBoxId // ignore: cast_nullable_to_non_nullable
as String,siteId: null == siteId ? _self.siteId : siteId // ignore: cast_nullable_to_non_nullable
as String,takenAt: null == takenAt ? _self.takenAt : takenAt // ignore: cast_nullable_to_non_nullable
as DateTime,contentType: null == contentType ? _self.contentType : contentType // ignore: cast_nullable_to_non_nullable
as String,sizeBytes: null == sizeBytes ? _self.sizeBytes : sizeBytes // ignore: cast_nullable_to_non_nullable
as int,contentStatus: null == contentStatus ? _self.contentStatus : contentStatus // ignore: cast_nullable_to_non_nullable
as PhotoContentStatus,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
