// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'cash_holder_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CashHolderResponse {

 String get holderUserId; String get holderName; int get openBoxCount; double get receivedAmount; double get returnedAmount; double get spentAmount; double get balance; double get available; int get toControlCount; double get toControlAmount; double get rejectedAmount; List<CashBoxMark> get marks; List<CashBoxResponse> get boxes;
/// Create a copy of CashHolderResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CashHolderResponseCopyWith<CashHolderResponse> get copyWith => _$CashHolderResponseCopyWithImpl<CashHolderResponse>(this as CashHolderResponse, _$identity);

  /// Serializes this CashHolderResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CashHolderResponse&&(identical(other.holderUserId, holderUserId) || other.holderUserId == holderUserId)&&(identical(other.holderName, holderName) || other.holderName == holderName)&&(identical(other.openBoxCount, openBoxCount) || other.openBoxCount == openBoxCount)&&(identical(other.receivedAmount, receivedAmount) || other.receivedAmount == receivedAmount)&&(identical(other.returnedAmount, returnedAmount) || other.returnedAmount == returnedAmount)&&(identical(other.spentAmount, spentAmount) || other.spentAmount == spentAmount)&&(identical(other.balance, balance) || other.balance == balance)&&(identical(other.available, available) || other.available == available)&&(identical(other.toControlCount, toControlCount) || other.toControlCount == toControlCount)&&(identical(other.toControlAmount, toControlAmount) || other.toControlAmount == toControlAmount)&&(identical(other.rejectedAmount, rejectedAmount) || other.rejectedAmount == rejectedAmount)&&const DeepCollectionEquality().equals(other.marks, marks)&&const DeepCollectionEquality().equals(other.boxes, boxes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,holderUserId,holderName,openBoxCount,receivedAmount,returnedAmount,spentAmount,balance,available,toControlCount,toControlAmount,rejectedAmount,const DeepCollectionEquality().hash(marks),const DeepCollectionEquality().hash(boxes));

@override
String toString() {
  return 'CashHolderResponse(holderUserId: $holderUserId, holderName: $holderName, openBoxCount: $openBoxCount, receivedAmount: $receivedAmount, returnedAmount: $returnedAmount, spentAmount: $spentAmount, balance: $balance, available: $available, toControlCount: $toControlCount, toControlAmount: $toControlAmount, rejectedAmount: $rejectedAmount, marks: $marks, boxes: $boxes)';
}


}

/// @nodoc
abstract mixin class $CashHolderResponseCopyWith<$Res>  {
  factory $CashHolderResponseCopyWith(CashHolderResponse value, $Res Function(CashHolderResponse) _then) = _$CashHolderResponseCopyWithImpl;
@useResult
$Res call({
 String holderUserId, String holderName, int openBoxCount, double receivedAmount, double returnedAmount, double spentAmount, double balance, double available, int toControlCount, double toControlAmount, double rejectedAmount, List<CashBoxMark> marks, List<CashBoxResponse> boxes
});



}
/// @nodoc
class _$CashHolderResponseCopyWithImpl<$Res>
    implements $CashHolderResponseCopyWith<$Res> {
  _$CashHolderResponseCopyWithImpl(this._self, this._then);

  final CashHolderResponse _self;
  final $Res Function(CashHolderResponse) _then;

/// Create a copy of CashHolderResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? holderUserId = null,Object? holderName = null,Object? openBoxCount = null,Object? receivedAmount = null,Object? returnedAmount = null,Object? spentAmount = null,Object? balance = null,Object? available = null,Object? toControlCount = null,Object? toControlAmount = null,Object? rejectedAmount = null,Object? marks = null,Object? boxes = null,}) {
  return _then(_self.copyWith(
holderUserId: null == holderUserId ? _self.holderUserId : holderUserId // ignore: cast_nullable_to_non_nullable
as String,holderName: null == holderName ? _self.holderName : holderName // ignore: cast_nullable_to_non_nullable
as String,openBoxCount: null == openBoxCount ? _self.openBoxCount : openBoxCount // ignore: cast_nullable_to_non_nullable
as int,receivedAmount: null == receivedAmount ? _self.receivedAmount : receivedAmount // ignore: cast_nullable_to_non_nullable
as double,returnedAmount: null == returnedAmount ? _self.returnedAmount : returnedAmount // ignore: cast_nullable_to_non_nullable
as double,spentAmount: null == spentAmount ? _self.spentAmount : spentAmount // ignore: cast_nullable_to_non_nullable
as double,balance: null == balance ? _self.balance : balance // ignore: cast_nullable_to_non_nullable
as double,available: null == available ? _self.available : available // ignore: cast_nullable_to_non_nullable
as double,toControlCount: null == toControlCount ? _self.toControlCount : toControlCount // ignore: cast_nullable_to_non_nullable
as int,toControlAmount: null == toControlAmount ? _self.toControlAmount : toControlAmount // ignore: cast_nullable_to_non_nullable
as double,rejectedAmount: null == rejectedAmount ? _self.rejectedAmount : rejectedAmount // ignore: cast_nullable_to_non_nullable
as double,marks: null == marks ? _self.marks : marks // ignore: cast_nullable_to_non_nullable
as List<CashBoxMark>,boxes: null == boxes ? _self.boxes : boxes // ignore: cast_nullable_to_non_nullable
as List<CashBoxResponse>,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _CashHolderResponse implements CashHolderResponse {
  const _CashHolderResponse({required this.holderUserId, required this.holderName, required this.openBoxCount, required this.receivedAmount, required this.returnedAmount, required this.spentAmount, required this.balance, required this.available, required this.toControlCount, required this.toControlAmount, required this.rejectedAmount, required final  List<CashBoxMark> marks, required final  List<CashBoxResponse> boxes}): _marks = marks,_boxes = boxes;
  factory _CashHolderResponse.fromJson(Map<String, dynamic> json) => _$CashHolderResponseFromJson(json);

@override final  String holderUserId;
@override final  String holderName;
@override final  int openBoxCount;
@override final  double receivedAmount;
@override final  double returnedAmount;
@override final  double spentAmount;
@override final  double balance;
@override final  double available;
@override final  int toControlCount;
@override final  double toControlAmount;
@override final  double rejectedAmount;
 final  List<CashBoxMark> _marks;
@override List<CashBoxMark> get marks {
  if (_marks is EqualUnmodifiableListView) return _marks;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_marks);
}

 final  List<CashBoxResponse> _boxes;
@override List<CashBoxResponse> get boxes {
  if (_boxes is EqualUnmodifiableListView) return _boxes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_boxes);
}


/// Create a copy of CashHolderResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CashHolderResponseCopyWith<_CashHolderResponse> get copyWith => __$CashHolderResponseCopyWithImpl<_CashHolderResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CashHolderResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CashHolderResponse&&(identical(other.holderUserId, holderUserId) || other.holderUserId == holderUserId)&&(identical(other.holderName, holderName) || other.holderName == holderName)&&(identical(other.openBoxCount, openBoxCount) || other.openBoxCount == openBoxCount)&&(identical(other.receivedAmount, receivedAmount) || other.receivedAmount == receivedAmount)&&(identical(other.returnedAmount, returnedAmount) || other.returnedAmount == returnedAmount)&&(identical(other.spentAmount, spentAmount) || other.spentAmount == spentAmount)&&(identical(other.balance, balance) || other.balance == balance)&&(identical(other.available, available) || other.available == available)&&(identical(other.toControlCount, toControlCount) || other.toControlCount == toControlCount)&&(identical(other.toControlAmount, toControlAmount) || other.toControlAmount == toControlAmount)&&(identical(other.rejectedAmount, rejectedAmount) || other.rejectedAmount == rejectedAmount)&&const DeepCollectionEquality().equals(other._marks, _marks)&&const DeepCollectionEquality().equals(other._boxes, _boxes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,holderUserId,holderName,openBoxCount,receivedAmount,returnedAmount,spentAmount,balance,available,toControlCount,toControlAmount,rejectedAmount,const DeepCollectionEquality().hash(_marks),const DeepCollectionEquality().hash(_boxes));

@override
String toString() {
  return 'CashHolderResponse(holderUserId: $holderUserId, holderName: $holderName, openBoxCount: $openBoxCount, receivedAmount: $receivedAmount, returnedAmount: $returnedAmount, spentAmount: $spentAmount, balance: $balance, available: $available, toControlCount: $toControlCount, toControlAmount: $toControlAmount, rejectedAmount: $rejectedAmount, marks: $marks, boxes: $boxes)';
}


}

/// @nodoc
abstract mixin class _$CashHolderResponseCopyWith<$Res> implements $CashHolderResponseCopyWith<$Res> {
  factory _$CashHolderResponseCopyWith(_CashHolderResponse value, $Res Function(_CashHolderResponse) _then) = __$CashHolderResponseCopyWithImpl;
@override @useResult
$Res call({
 String holderUserId, String holderName, int openBoxCount, double receivedAmount, double returnedAmount, double spentAmount, double balance, double available, int toControlCount, double toControlAmount, double rejectedAmount, List<CashBoxMark> marks, List<CashBoxResponse> boxes
});



}
/// @nodoc
class __$CashHolderResponseCopyWithImpl<$Res>
    implements _$CashHolderResponseCopyWith<$Res> {
  __$CashHolderResponseCopyWithImpl(this._self, this._then);

  final _CashHolderResponse _self;
  final $Res Function(_CashHolderResponse) _then;

/// Create a copy of CashHolderResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? holderUserId = null,Object? holderName = null,Object? openBoxCount = null,Object? receivedAmount = null,Object? returnedAmount = null,Object? spentAmount = null,Object? balance = null,Object? available = null,Object? toControlCount = null,Object? toControlAmount = null,Object? rejectedAmount = null,Object? marks = null,Object? boxes = null,}) {
  return _then(_CashHolderResponse(
holderUserId: null == holderUserId ? _self.holderUserId : holderUserId // ignore: cast_nullable_to_non_nullable
as String,holderName: null == holderName ? _self.holderName : holderName // ignore: cast_nullable_to_non_nullable
as String,openBoxCount: null == openBoxCount ? _self.openBoxCount : openBoxCount // ignore: cast_nullable_to_non_nullable
as int,receivedAmount: null == receivedAmount ? _self.receivedAmount : receivedAmount // ignore: cast_nullable_to_non_nullable
as double,returnedAmount: null == returnedAmount ? _self.returnedAmount : returnedAmount // ignore: cast_nullable_to_non_nullable
as double,spentAmount: null == spentAmount ? _self.spentAmount : spentAmount // ignore: cast_nullable_to_non_nullable
as double,balance: null == balance ? _self.balance : balance // ignore: cast_nullable_to_non_nullable
as double,available: null == available ? _self.available : available // ignore: cast_nullable_to_non_nullable
as double,toControlCount: null == toControlCount ? _self.toControlCount : toControlCount // ignore: cast_nullable_to_non_nullable
as int,toControlAmount: null == toControlAmount ? _self.toControlAmount : toControlAmount // ignore: cast_nullable_to_non_nullable
as double,rejectedAmount: null == rejectedAmount ? _self.rejectedAmount : rejectedAmount // ignore: cast_nullable_to_non_nullable
as double,marks: null == marks ? _self._marks : marks // ignore: cast_nullable_to_non_nullable
as List<CashBoxMark>,boxes: null == boxes ? _self._boxes : boxes // ignore: cast_nullable_to_non_nullable
as List<CashBoxResponse>,
  ));
}


}

// dart format on
