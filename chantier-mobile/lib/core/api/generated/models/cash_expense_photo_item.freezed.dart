// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'cash_expense_photo_item.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CashExpensePhotoItem {

 String get id; PhotoContentStatus get contentStatus; int get sizeBytes; DateTime get takenAt; DateTime get createdAt; String? get createdByName;
/// Create a copy of CashExpensePhotoItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CashExpensePhotoItemCopyWith<CashExpensePhotoItem> get copyWith => _$CashExpensePhotoItemCopyWithImpl<CashExpensePhotoItem>(this as CashExpensePhotoItem, _$identity);

  /// Serializes this CashExpensePhotoItem to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CashExpensePhotoItem&&(identical(other.id, id) || other.id == id)&&(identical(other.contentStatus, contentStatus) || other.contentStatus == contentStatus)&&(identical(other.sizeBytes, sizeBytes) || other.sizeBytes == sizeBytes)&&(identical(other.takenAt, takenAt) || other.takenAt == takenAt)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.createdByName, createdByName) || other.createdByName == createdByName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,contentStatus,sizeBytes,takenAt,createdAt,createdByName);

@override
String toString() {
  return 'CashExpensePhotoItem(id: $id, contentStatus: $contentStatus, sizeBytes: $sizeBytes, takenAt: $takenAt, createdAt: $createdAt, createdByName: $createdByName)';
}


}

/// @nodoc
abstract mixin class $CashExpensePhotoItemCopyWith<$Res>  {
  factory $CashExpensePhotoItemCopyWith(CashExpensePhotoItem value, $Res Function(CashExpensePhotoItem) _then) = _$CashExpensePhotoItemCopyWithImpl;
@useResult
$Res call({
 String id, PhotoContentStatus contentStatus, int sizeBytes, DateTime takenAt, DateTime createdAt, String? createdByName
});



}
/// @nodoc
class _$CashExpensePhotoItemCopyWithImpl<$Res>
    implements $CashExpensePhotoItemCopyWith<$Res> {
  _$CashExpensePhotoItemCopyWithImpl(this._self, this._then);

  final CashExpensePhotoItem _self;
  final $Res Function(CashExpensePhotoItem) _then;

/// Create a copy of CashExpensePhotoItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? contentStatus = null,Object? sizeBytes = null,Object? takenAt = null,Object? createdAt = null,Object? createdByName = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,contentStatus: null == contentStatus ? _self.contentStatus : contentStatus // ignore: cast_nullable_to_non_nullable
as PhotoContentStatus,sizeBytes: null == sizeBytes ? _self.sizeBytes : sizeBytes // ignore: cast_nullable_to_non_nullable
as int,takenAt: null == takenAt ? _self.takenAt : takenAt // ignore: cast_nullable_to_non_nullable
as DateTime,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,createdByName: freezed == createdByName ? _self.createdByName : createdByName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _CashExpensePhotoItem implements CashExpensePhotoItem {
  const _CashExpensePhotoItem({required this.id, required this.contentStatus, required this.sizeBytes, required this.takenAt, required this.createdAt, required this.createdByName});
  factory _CashExpensePhotoItem.fromJson(Map<String, dynamic> json) => _$CashExpensePhotoItemFromJson(json);

@override final  String id;
@override final  PhotoContentStatus contentStatus;
@override final  int sizeBytes;
@override final  DateTime takenAt;
@override final  DateTime createdAt;
@override final  String? createdByName;

/// Create a copy of CashExpensePhotoItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CashExpensePhotoItemCopyWith<_CashExpensePhotoItem> get copyWith => __$CashExpensePhotoItemCopyWithImpl<_CashExpensePhotoItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CashExpensePhotoItemToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CashExpensePhotoItem&&(identical(other.id, id) || other.id == id)&&(identical(other.contentStatus, contentStatus) || other.contentStatus == contentStatus)&&(identical(other.sizeBytes, sizeBytes) || other.sizeBytes == sizeBytes)&&(identical(other.takenAt, takenAt) || other.takenAt == takenAt)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.createdByName, createdByName) || other.createdByName == createdByName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,contentStatus,sizeBytes,takenAt,createdAt,createdByName);

@override
String toString() {
  return 'CashExpensePhotoItem(id: $id, contentStatus: $contentStatus, sizeBytes: $sizeBytes, takenAt: $takenAt, createdAt: $createdAt, createdByName: $createdByName)';
}


}

/// @nodoc
abstract mixin class _$CashExpensePhotoItemCopyWith<$Res> implements $CashExpensePhotoItemCopyWith<$Res> {
  factory _$CashExpensePhotoItemCopyWith(_CashExpensePhotoItem value, $Res Function(_CashExpensePhotoItem) _then) = __$CashExpensePhotoItemCopyWithImpl;
@override @useResult
$Res call({
 String id, PhotoContentStatus contentStatus, int sizeBytes, DateTime takenAt, DateTime createdAt, String? createdByName
});



}
/// @nodoc
class __$CashExpensePhotoItemCopyWithImpl<$Res>
    implements _$CashExpensePhotoItemCopyWith<$Res> {
  __$CashExpensePhotoItemCopyWithImpl(this._self, this._then);

  final _CashExpensePhotoItem _self;
  final $Res Function(_CashExpensePhotoItem) _then;

/// Create a copy of CashExpensePhotoItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? contentStatus = null,Object? sizeBytes = null,Object? takenAt = null,Object? createdAt = null,Object? createdByName = freezed,}) {
  return _then(_CashExpensePhotoItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,contentStatus: null == contentStatus ? _self.contentStatus : contentStatus // ignore: cast_nullable_to_non_nullable
as PhotoContentStatus,sizeBytes: null == sizeBytes ? _self.sizeBytes : sizeBytes // ignore: cast_nullable_to_non_nullable
as int,takenAt: null == takenAt ? _self.takenAt : takenAt // ignore: cast_nullable_to_non_nullable
as DateTime,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,createdByName: freezed == createdByName ? _self.createdByName : createdByName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
