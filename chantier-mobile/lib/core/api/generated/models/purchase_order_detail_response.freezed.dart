// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'purchase_order_detail_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PurchaseOrderDetailResponse {

 String get id; String get number; DateTime get orderDate; String get supplierId; String? get supplierName; String get siteId; String get siteCode; String get siteName; List<MaterialRequestResponse> get lines; String? get supplierPhone; String? get siteNameAr;/// Total du bon ; absent sans `Prices.View` (construit uniquement par CommercialProjection).
 PurchaseOrderCommercialResponse? get commercial;
/// Create a copy of PurchaseOrderDetailResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PurchaseOrderDetailResponseCopyWith<PurchaseOrderDetailResponse> get copyWith => _$PurchaseOrderDetailResponseCopyWithImpl<PurchaseOrderDetailResponse>(this as PurchaseOrderDetailResponse, _$identity);

  /// Serializes this PurchaseOrderDetailResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PurchaseOrderDetailResponse&&(identical(other.id, id) || other.id == id)&&(identical(other.number, number) || other.number == number)&&(identical(other.orderDate, orderDate) || other.orderDate == orderDate)&&(identical(other.supplierId, supplierId) || other.supplierId == supplierId)&&(identical(other.supplierName, supplierName) || other.supplierName == supplierName)&&(identical(other.siteId, siteId) || other.siteId == siteId)&&(identical(other.siteCode, siteCode) || other.siteCode == siteCode)&&(identical(other.siteName, siteName) || other.siteName == siteName)&&const DeepCollectionEquality().equals(other.lines, lines)&&(identical(other.supplierPhone, supplierPhone) || other.supplierPhone == supplierPhone)&&(identical(other.siteNameAr, siteNameAr) || other.siteNameAr == siteNameAr)&&(identical(other.commercial, commercial) || other.commercial == commercial));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,number,orderDate,supplierId,supplierName,siteId,siteCode,siteName,const DeepCollectionEquality().hash(lines),supplierPhone,siteNameAr,commercial);

@override
String toString() {
  return 'PurchaseOrderDetailResponse(id: $id, number: $number, orderDate: $orderDate, supplierId: $supplierId, supplierName: $supplierName, siteId: $siteId, siteCode: $siteCode, siteName: $siteName, lines: $lines, supplierPhone: $supplierPhone, siteNameAr: $siteNameAr, commercial: $commercial)';
}


}

/// @nodoc
abstract mixin class $PurchaseOrderDetailResponseCopyWith<$Res>  {
  factory $PurchaseOrderDetailResponseCopyWith(PurchaseOrderDetailResponse value, $Res Function(PurchaseOrderDetailResponse) _then) = _$PurchaseOrderDetailResponseCopyWithImpl;
@useResult
$Res call({
 String id, String number, DateTime orderDate, String supplierId, String? supplierName, String siteId, String siteCode, String siteName, List<MaterialRequestResponse> lines, String? supplierPhone, String? siteNameAr, PurchaseOrderCommercialResponse? commercial
});



}
/// @nodoc
class _$PurchaseOrderDetailResponseCopyWithImpl<$Res>
    implements $PurchaseOrderDetailResponseCopyWith<$Res> {
  _$PurchaseOrderDetailResponseCopyWithImpl(this._self, this._then);

  final PurchaseOrderDetailResponse _self;
  final $Res Function(PurchaseOrderDetailResponse) _then;

/// Create a copy of PurchaseOrderDetailResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? number = null,Object? orderDate = null,Object? supplierId = null,Object? supplierName = freezed,Object? siteId = null,Object? siteCode = null,Object? siteName = null,Object? lines = null,Object? supplierPhone = freezed,Object? siteNameAr = freezed,Object? commercial = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as String,orderDate: null == orderDate ? _self.orderDate : orderDate // ignore: cast_nullable_to_non_nullable
as DateTime,supplierId: null == supplierId ? _self.supplierId : supplierId // ignore: cast_nullable_to_non_nullable
as String,supplierName: freezed == supplierName ? _self.supplierName : supplierName // ignore: cast_nullable_to_non_nullable
as String?,siteId: null == siteId ? _self.siteId : siteId // ignore: cast_nullable_to_non_nullable
as String,siteCode: null == siteCode ? _self.siteCode : siteCode // ignore: cast_nullable_to_non_nullable
as String,siteName: null == siteName ? _self.siteName : siteName // ignore: cast_nullable_to_non_nullable
as String,lines: null == lines ? _self.lines : lines // ignore: cast_nullable_to_non_nullable
as List<MaterialRequestResponse>,supplierPhone: freezed == supplierPhone ? _self.supplierPhone : supplierPhone // ignore: cast_nullable_to_non_nullable
as String?,siteNameAr: freezed == siteNameAr ? _self.siteNameAr : siteNameAr // ignore: cast_nullable_to_non_nullable
as String?,commercial: freezed == commercial ? _self.commercial : commercial // ignore: cast_nullable_to_non_nullable
as PurchaseOrderCommercialResponse?,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _PurchaseOrderDetailResponse implements PurchaseOrderDetailResponse {
  const _PurchaseOrderDetailResponse({required this.id, required this.number, required this.orderDate, required this.supplierId, required this.supplierName, required this.siteId, required this.siteCode, required this.siteName, required final  List<MaterialRequestResponse> lines, this.supplierPhone, this.siteNameAr, this.commercial}): _lines = lines;
  factory _PurchaseOrderDetailResponse.fromJson(Map<String, dynamic> json) => _$PurchaseOrderDetailResponseFromJson(json);

@override final  String id;
@override final  String number;
@override final  DateTime orderDate;
@override final  String supplierId;
@override final  String? supplierName;
@override final  String siteId;
@override final  String siteCode;
@override final  String siteName;
 final  List<MaterialRequestResponse> _lines;
@override List<MaterialRequestResponse> get lines {
  if (_lines is EqualUnmodifiableListView) return _lines;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_lines);
}

@override final  String? supplierPhone;
@override final  String? siteNameAr;
/// Total du bon ; absent sans `Prices.View` (construit uniquement par CommercialProjection).
@override final  PurchaseOrderCommercialResponse? commercial;

/// Create a copy of PurchaseOrderDetailResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PurchaseOrderDetailResponseCopyWith<_PurchaseOrderDetailResponse> get copyWith => __$PurchaseOrderDetailResponseCopyWithImpl<_PurchaseOrderDetailResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PurchaseOrderDetailResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PurchaseOrderDetailResponse&&(identical(other.id, id) || other.id == id)&&(identical(other.number, number) || other.number == number)&&(identical(other.orderDate, orderDate) || other.orderDate == orderDate)&&(identical(other.supplierId, supplierId) || other.supplierId == supplierId)&&(identical(other.supplierName, supplierName) || other.supplierName == supplierName)&&(identical(other.siteId, siteId) || other.siteId == siteId)&&(identical(other.siteCode, siteCode) || other.siteCode == siteCode)&&(identical(other.siteName, siteName) || other.siteName == siteName)&&const DeepCollectionEquality().equals(other._lines, _lines)&&(identical(other.supplierPhone, supplierPhone) || other.supplierPhone == supplierPhone)&&(identical(other.siteNameAr, siteNameAr) || other.siteNameAr == siteNameAr)&&(identical(other.commercial, commercial) || other.commercial == commercial));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,number,orderDate,supplierId,supplierName,siteId,siteCode,siteName,const DeepCollectionEquality().hash(_lines),supplierPhone,siteNameAr,commercial);

@override
String toString() {
  return 'PurchaseOrderDetailResponse(id: $id, number: $number, orderDate: $orderDate, supplierId: $supplierId, supplierName: $supplierName, siteId: $siteId, siteCode: $siteCode, siteName: $siteName, lines: $lines, supplierPhone: $supplierPhone, siteNameAr: $siteNameAr, commercial: $commercial)';
}


}

/// @nodoc
abstract mixin class _$PurchaseOrderDetailResponseCopyWith<$Res> implements $PurchaseOrderDetailResponseCopyWith<$Res> {
  factory _$PurchaseOrderDetailResponseCopyWith(_PurchaseOrderDetailResponse value, $Res Function(_PurchaseOrderDetailResponse) _then) = __$PurchaseOrderDetailResponseCopyWithImpl;
@override @useResult
$Res call({
 String id, String number, DateTime orderDate, String supplierId, String? supplierName, String siteId, String siteCode, String siteName, List<MaterialRequestResponse> lines, String? supplierPhone, String? siteNameAr, PurchaseOrderCommercialResponse? commercial
});



}
/// @nodoc
class __$PurchaseOrderDetailResponseCopyWithImpl<$Res>
    implements _$PurchaseOrderDetailResponseCopyWith<$Res> {
  __$PurchaseOrderDetailResponseCopyWithImpl(this._self, this._then);

  final _PurchaseOrderDetailResponse _self;
  final $Res Function(_PurchaseOrderDetailResponse) _then;

/// Create a copy of PurchaseOrderDetailResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? number = null,Object? orderDate = null,Object? supplierId = null,Object? supplierName = freezed,Object? siteId = null,Object? siteCode = null,Object? siteName = null,Object? lines = null,Object? supplierPhone = freezed,Object? siteNameAr = freezed,Object? commercial = freezed,}) {
  return _then(_PurchaseOrderDetailResponse(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as String,orderDate: null == orderDate ? _self.orderDate : orderDate // ignore: cast_nullable_to_non_nullable
as DateTime,supplierId: null == supplierId ? _self.supplierId : supplierId // ignore: cast_nullable_to_non_nullable
as String,supplierName: freezed == supplierName ? _self.supplierName : supplierName // ignore: cast_nullable_to_non_nullable
as String?,siteId: null == siteId ? _self.siteId : siteId // ignore: cast_nullable_to_non_nullable
as String,siteCode: null == siteCode ? _self.siteCode : siteCode // ignore: cast_nullable_to_non_nullable
as String,siteName: null == siteName ? _self.siteName : siteName // ignore: cast_nullable_to_non_nullable
as String,lines: null == lines ? _self._lines : lines // ignore: cast_nullable_to_non_nullable
as List<MaterialRequestResponse>,supplierPhone: freezed == supplierPhone ? _self.supplierPhone : supplierPhone // ignore: cast_nullable_to_non_nullable
as String?,siteNameAr: freezed == siteNameAr ? _self.siteNameAr : siteNameAr // ignore: cast_nullable_to_non_nullable
as String?,commercial: freezed == commercial ? _self.commercial : commercial // ignore: cast_nullable_to_non_nullable
as PurchaseOrderCommercialResponse?,
  ));
}


}

// dart format on
