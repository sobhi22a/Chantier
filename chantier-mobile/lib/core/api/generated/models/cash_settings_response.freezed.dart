// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'cash_settings_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CashSettingsResponse {

 bool get openingEnabled; int get oldExpenseDays; double? get largeAmountThreshold; int get maxPhotosPerExpense; int get maxPhotoBytes; int get noteMaxLength; int get beneficiaryMaxLength; int get referenceMaxLength; CashReasonsResponse get reasons;
/// Create a copy of CashSettingsResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CashSettingsResponseCopyWith<CashSettingsResponse> get copyWith => _$CashSettingsResponseCopyWithImpl<CashSettingsResponse>(this as CashSettingsResponse, _$identity);

  /// Serializes this CashSettingsResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CashSettingsResponse&&(identical(other.openingEnabled, openingEnabled) || other.openingEnabled == openingEnabled)&&(identical(other.oldExpenseDays, oldExpenseDays) || other.oldExpenseDays == oldExpenseDays)&&(identical(other.largeAmountThreshold, largeAmountThreshold) || other.largeAmountThreshold == largeAmountThreshold)&&(identical(other.maxPhotosPerExpense, maxPhotosPerExpense) || other.maxPhotosPerExpense == maxPhotosPerExpense)&&(identical(other.maxPhotoBytes, maxPhotoBytes) || other.maxPhotoBytes == maxPhotoBytes)&&(identical(other.noteMaxLength, noteMaxLength) || other.noteMaxLength == noteMaxLength)&&(identical(other.beneficiaryMaxLength, beneficiaryMaxLength) || other.beneficiaryMaxLength == beneficiaryMaxLength)&&(identical(other.referenceMaxLength, referenceMaxLength) || other.referenceMaxLength == referenceMaxLength)&&(identical(other.reasons, reasons) || other.reasons == reasons));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,openingEnabled,oldExpenseDays,largeAmountThreshold,maxPhotosPerExpense,maxPhotoBytes,noteMaxLength,beneficiaryMaxLength,referenceMaxLength,reasons);

@override
String toString() {
  return 'CashSettingsResponse(openingEnabled: $openingEnabled, oldExpenseDays: $oldExpenseDays, largeAmountThreshold: $largeAmountThreshold, maxPhotosPerExpense: $maxPhotosPerExpense, maxPhotoBytes: $maxPhotoBytes, noteMaxLength: $noteMaxLength, beneficiaryMaxLength: $beneficiaryMaxLength, referenceMaxLength: $referenceMaxLength, reasons: $reasons)';
}


}

/// @nodoc
abstract mixin class $CashSettingsResponseCopyWith<$Res>  {
  factory $CashSettingsResponseCopyWith(CashSettingsResponse value, $Res Function(CashSettingsResponse) _then) = _$CashSettingsResponseCopyWithImpl;
@useResult
$Res call({
 bool openingEnabled, int oldExpenseDays, double? largeAmountThreshold, int maxPhotosPerExpense, int maxPhotoBytes, int noteMaxLength, int beneficiaryMaxLength, int referenceMaxLength, CashReasonsResponse reasons
});



}
/// @nodoc
class _$CashSettingsResponseCopyWithImpl<$Res>
    implements $CashSettingsResponseCopyWith<$Res> {
  _$CashSettingsResponseCopyWithImpl(this._self, this._then);

  final CashSettingsResponse _self;
  final $Res Function(CashSettingsResponse) _then;

/// Create a copy of CashSettingsResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? openingEnabled = null,Object? oldExpenseDays = null,Object? largeAmountThreshold = freezed,Object? maxPhotosPerExpense = null,Object? maxPhotoBytes = null,Object? noteMaxLength = null,Object? beneficiaryMaxLength = null,Object? referenceMaxLength = null,Object? reasons = null,}) {
  return _then(_self.copyWith(
openingEnabled: null == openingEnabled ? _self.openingEnabled : openingEnabled // ignore: cast_nullable_to_non_nullable
as bool,oldExpenseDays: null == oldExpenseDays ? _self.oldExpenseDays : oldExpenseDays // ignore: cast_nullable_to_non_nullable
as int,largeAmountThreshold: freezed == largeAmountThreshold ? _self.largeAmountThreshold : largeAmountThreshold // ignore: cast_nullable_to_non_nullable
as double?,maxPhotosPerExpense: null == maxPhotosPerExpense ? _self.maxPhotosPerExpense : maxPhotosPerExpense // ignore: cast_nullable_to_non_nullable
as int,maxPhotoBytes: null == maxPhotoBytes ? _self.maxPhotoBytes : maxPhotoBytes // ignore: cast_nullable_to_non_nullable
as int,noteMaxLength: null == noteMaxLength ? _self.noteMaxLength : noteMaxLength // ignore: cast_nullable_to_non_nullable
as int,beneficiaryMaxLength: null == beneficiaryMaxLength ? _self.beneficiaryMaxLength : beneficiaryMaxLength // ignore: cast_nullable_to_non_nullable
as int,referenceMaxLength: null == referenceMaxLength ? _self.referenceMaxLength : referenceMaxLength // ignore: cast_nullable_to_non_nullable
as int,reasons: null == reasons ? _self.reasons : reasons // ignore: cast_nullable_to_non_nullable
as CashReasonsResponse,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _CashSettingsResponse implements CashSettingsResponse {
  const _CashSettingsResponse({required this.openingEnabled, required this.oldExpenseDays, required this.largeAmountThreshold, required this.maxPhotosPerExpense, required this.maxPhotoBytes, required this.noteMaxLength, required this.beneficiaryMaxLength, required this.referenceMaxLength, required this.reasons});
  factory _CashSettingsResponse.fromJson(Map<String, dynamic> json) => _$CashSettingsResponseFromJson(json);

@override final  bool openingEnabled;
@override final  int oldExpenseDays;
@override final  double? largeAmountThreshold;
@override final  int maxPhotosPerExpense;
@override final  int maxPhotoBytes;
@override final  int noteMaxLength;
@override final  int beneficiaryMaxLength;
@override final  int referenceMaxLength;
@override final  CashReasonsResponse reasons;

/// Create a copy of CashSettingsResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CashSettingsResponseCopyWith<_CashSettingsResponse> get copyWith => __$CashSettingsResponseCopyWithImpl<_CashSettingsResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CashSettingsResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CashSettingsResponse&&(identical(other.openingEnabled, openingEnabled) || other.openingEnabled == openingEnabled)&&(identical(other.oldExpenseDays, oldExpenseDays) || other.oldExpenseDays == oldExpenseDays)&&(identical(other.largeAmountThreshold, largeAmountThreshold) || other.largeAmountThreshold == largeAmountThreshold)&&(identical(other.maxPhotosPerExpense, maxPhotosPerExpense) || other.maxPhotosPerExpense == maxPhotosPerExpense)&&(identical(other.maxPhotoBytes, maxPhotoBytes) || other.maxPhotoBytes == maxPhotoBytes)&&(identical(other.noteMaxLength, noteMaxLength) || other.noteMaxLength == noteMaxLength)&&(identical(other.beneficiaryMaxLength, beneficiaryMaxLength) || other.beneficiaryMaxLength == beneficiaryMaxLength)&&(identical(other.referenceMaxLength, referenceMaxLength) || other.referenceMaxLength == referenceMaxLength)&&(identical(other.reasons, reasons) || other.reasons == reasons));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,openingEnabled,oldExpenseDays,largeAmountThreshold,maxPhotosPerExpense,maxPhotoBytes,noteMaxLength,beneficiaryMaxLength,referenceMaxLength,reasons);

@override
String toString() {
  return 'CashSettingsResponse(openingEnabled: $openingEnabled, oldExpenseDays: $oldExpenseDays, largeAmountThreshold: $largeAmountThreshold, maxPhotosPerExpense: $maxPhotosPerExpense, maxPhotoBytes: $maxPhotoBytes, noteMaxLength: $noteMaxLength, beneficiaryMaxLength: $beneficiaryMaxLength, referenceMaxLength: $referenceMaxLength, reasons: $reasons)';
}


}

/// @nodoc
abstract mixin class _$CashSettingsResponseCopyWith<$Res> implements $CashSettingsResponseCopyWith<$Res> {
  factory _$CashSettingsResponseCopyWith(_CashSettingsResponse value, $Res Function(_CashSettingsResponse) _then) = __$CashSettingsResponseCopyWithImpl;
@override @useResult
$Res call({
 bool openingEnabled, int oldExpenseDays, double? largeAmountThreshold, int maxPhotosPerExpense, int maxPhotoBytes, int noteMaxLength, int beneficiaryMaxLength, int referenceMaxLength, CashReasonsResponse reasons
});



}
/// @nodoc
class __$CashSettingsResponseCopyWithImpl<$Res>
    implements _$CashSettingsResponseCopyWith<$Res> {
  __$CashSettingsResponseCopyWithImpl(this._self, this._then);

  final _CashSettingsResponse _self;
  final $Res Function(_CashSettingsResponse) _then;

/// Create a copy of CashSettingsResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? openingEnabled = null,Object? oldExpenseDays = null,Object? largeAmountThreshold = freezed,Object? maxPhotosPerExpense = null,Object? maxPhotoBytes = null,Object? noteMaxLength = null,Object? beneficiaryMaxLength = null,Object? referenceMaxLength = null,Object? reasons = null,}) {
  return _then(_CashSettingsResponse(
openingEnabled: null == openingEnabled ? _self.openingEnabled : openingEnabled // ignore: cast_nullable_to_non_nullable
as bool,oldExpenseDays: null == oldExpenseDays ? _self.oldExpenseDays : oldExpenseDays // ignore: cast_nullable_to_non_nullable
as int,largeAmountThreshold: freezed == largeAmountThreshold ? _self.largeAmountThreshold : largeAmountThreshold // ignore: cast_nullable_to_non_nullable
as double?,maxPhotosPerExpense: null == maxPhotosPerExpense ? _self.maxPhotosPerExpense : maxPhotosPerExpense // ignore: cast_nullable_to_non_nullable
as int,maxPhotoBytes: null == maxPhotoBytes ? _self.maxPhotoBytes : maxPhotoBytes // ignore: cast_nullable_to_non_nullable
as int,noteMaxLength: null == noteMaxLength ? _self.noteMaxLength : noteMaxLength // ignore: cast_nullable_to_non_nullable
as int,beneficiaryMaxLength: null == beneficiaryMaxLength ? _self.beneficiaryMaxLength : beneficiaryMaxLength // ignore: cast_nullable_to_non_nullable
as int,referenceMaxLength: null == referenceMaxLength ? _self.referenceMaxLength : referenceMaxLength // ignore: cast_nullable_to_non_nullable
as int,reasons: null == reasons ? _self.reasons : reasons // ignore: cast_nullable_to_non_nullable
as CashReasonsResponse,
  ));
}


}

// dart format on
