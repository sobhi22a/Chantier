// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'cash_ledger_line.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CashLedgerLine {

 CashLedgerKind get kind; String get id; String get number; DateTime get date; String? get categoryId; String? get categoryNameFr; String? get categoryNameAr; String? get beneficiaryName; double get amount; double get effect; double get balanceAfter; String get status; List<CashExpenseMark> get marks; DateTime get createdAt;
/// Create a copy of CashLedgerLine
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CashLedgerLineCopyWith<CashLedgerLine> get copyWith => _$CashLedgerLineCopyWithImpl<CashLedgerLine>(this as CashLedgerLine, _$identity);

  /// Serializes this CashLedgerLine to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CashLedgerLine&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.id, id) || other.id == id)&&(identical(other.number, number) || other.number == number)&&(identical(other.date, date) || other.date == date)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.categoryNameFr, categoryNameFr) || other.categoryNameFr == categoryNameFr)&&(identical(other.categoryNameAr, categoryNameAr) || other.categoryNameAr == categoryNameAr)&&(identical(other.beneficiaryName, beneficiaryName) || other.beneficiaryName == beneficiaryName)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.effect, effect) || other.effect == effect)&&(identical(other.balanceAfter, balanceAfter) || other.balanceAfter == balanceAfter)&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other.marks, marks)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,kind,id,number,date,categoryId,categoryNameFr,categoryNameAr,beneficiaryName,amount,effect,balanceAfter,status,const DeepCollectionEquality().hash(marks),createdAt);

@override
String toString() {
  return 'CashLedgerLine(kind: $kind, id: $id, number: $number, date: $date, categoryId: $categoryId, categoryNameFr: $categoryNameFr, categoryNameAr: $categoryNameAr, beneficiaryName: $beneficiaryName, amount: $amount, effect: $effect, balanceAfter: $balanceAfter, status: $status, marks: $marks, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class $CashLedgerLineCopyWith<$Res>  {
  factory $CashLedgerLineCopyWith(CashLedgerLine value, $Res Function(CashLedgerLine) _then) = _$CashLedgerLineCopyWithImpl;
@useResult
$Res call({
 CashLedgerKind kind, String id, String number, DateTime date, String? categoryId, String? categoryNameFr, String? categoryNameAr, String? beneficiaryName, double amount, double effect, double balanceAfter, String status, List<CashExpenseMark> marks, DateTime createdAt
});



}
/// @nodoc
class _$CashLedgerLineCopyWithImpl<$Res>
    implements $CashLedgerLineCopyWith<$Res> {
  _$CashLedgerLineCopyWithImpl(this._self, this._then);

  final CashLedgerLine _self;
  final $Res Function(CashLedgerLine) _then;

/// Create a copy of CashLedgerLine
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? kind = null,Object? id = null,Object? number = null,Object? date = null,Object? categoryId = freezed,Object? categoryNameFr = freezed,Object? categoryNameAr = freezed,Object? beneficiaryName = freezed,Object? amount = null,Object? effect = null,Object? balanceAfter = null,Object? status = null,Object? marks = null,Object? createdAt = null,}) {
  return _then(_self.copyWith(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as CashLedgerKind,id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as String,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,categoryNameFr: freezed == categoryNameFr ? _self.categoryNameFr : categoryNameFr // ignore: cast_nullable_to_non_nullable
as String?,categoryNameAr: freezed == categoryNameAr ? _self.categoryNameAr : categoryNameAr // ignore: cast_nullable_to_non_nullable
as String?,beneficiaryName: freezed == beneficiaryName ? _self.beneficiaryName : beneficiaryName // ignore: cast_nullable_to_non_nullable
as String?,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as double,effect: null == effect ? _self.effect : effect // ignore: cast_nullable_to_non_nullable
as double,balanceAfter: null == balanceAfter ? _self.balanceAfter : balanceAfter // ignore: cast_nullable_to_non_nullable
as double,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,marks: null == marks ? _self.marks : marks // ignore: cast_nullable_to_non_nullable
as List<CashExpenseMark>,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _CashLedgerLine implements CashLedgerLine {
  const _CashLedgerLine({required this.kind, required this.id, required this.number, required this.date, required this.categoryId, required this.categoryNameFr, required this.categoryNameAr, required this.beneficiaryName, required this.amount, required this.effect, required this.balanceAfter, required this.status, required final  List<CashExpenseMark> marks, required this.createdAt}): _marks = marks;
  factory _CashLedgerLine.fromJson(Map<String, dynamic> json) => _$CashLedgerLineFromJson(json);

@override final  CashLedgerKind kind;
@override final  String id;
@override final  String number;
@override final  DateTime date;
@override final  String? categoryId;
@override final  String? categoryNameFr;
@override final  String? categoryNameAr;
@override final  String? beneficiaryName;
@override final  double amount;
@override final  double effect;
@override final  double balanceAfter;
@override final  String status;
 final  List<CashExpenseMark> _marks;
@override List<CashExpenseMark> get marks {
  if (_marks is EqualUnmodifiableListView) return _marks;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_marks);
}

@override final  DateTime createdAt;

/// Create a copy of CashLedgerLine
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CashLedgerLineCopyWith<_CashLedgerLine> get copyWith => __$CashLedgerLineCopyWithImpl<_CashLedgerLine>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CashLedgerLineToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CashLedgerLine&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.id, id) || other.id == id)&&(identical(other.number, number) || other.number == number)&&(identical(other.date, date) || other.date == date)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.categoryNameFr, categoryNameFr) || other.categoryNameFr == categoryNameFr)&&(identical(other.categoryNameAr, categoryNameAr) || other.categoryNameAr == categoryNameAr)&&(identical(other.beneficiaryName, beneficiaryName) || other.beneficiaryName == beneficiaryName)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.effect, effect) || other.effect == effect)&&(identical(other.balanceAfter, balanceAfter) || other.balanceAfter == balanceAfter)&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other._marks, _marks)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,kind,id,number,date,categoryId,categoryNameFr,categoryNameAr,beneficiaryName,amount,effect,balanceAfter,status,const DeepCollectionEquality().hash(_marks),createdAt);

@override
String toString() {
  return 'CashLedgerLine(kind: $kind, id: $id, number: $number, date: $date, categoryId: $categoryId, categoryNameFr: $categoryNameFr, categoryNameAr: $categoryNameAr, beneficiaryName: $beneficiaryName, amount: $amount, effect: $effect, balanceAfter: $balanceAfter, status: $status, marks: $marks, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$CashLedgerLineCopyWith<$Res> implements $CashLedgerLineCopyWith<$Res> {
  factory _$CashLedgerLineCopyWith(_CashLedgerLine value, $Res Function(_CashLedgerLine) _then) = __$CashLedgerLineCopyWithImpl;
@override @useResult
$Res call({
 CashLedgerKind kind, String id, String number, DateTime date, String? categoryId, String? categoryNameFr, String? categoryNameAr, String? beneficiaryName, double amount, double effect, double balanceAfter, String status, List<CashExpenseMark> marks, DateTime createdAt
});



}
/// @nodoc
class __$CashLedgerLineCopyWithImpl<$Res>
    implements _$CashLedgerLineCopyWith<$Res> {
  __$CashLedgerLineCopyWithImpl(this._self, this._then);

  final _CashLedgerLine _self;
  final $Res Function(_CashLedgerLine) _then;

/// Create a copy of CashLedgerLine
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? kind = null,Object? id = null,Object? number = null,Object? date = null,Object? categoryId = freezed,Object? categoryNameFr = freezed,Object? categoryNameAr = freezed,Object? beneficiaryName = freezed,Object? amount = null,Object? effect = null,Object? balanceAfter = null,Object? status = null,Object? marks = null,Object? createdAt = null,}) {
  return _then(_CashLedgerLine(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as CashLedgerKind,id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as String,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,categoryNameFr: freezed == categoryNameFr ? _self.categoryNameFr : categoryNameFr // ignore: cast_nullable_to_non_nullable
as String?,categoryNameAr: freezed == categoryNameAr ? _self.categoryNameAr : categoryNameAr // ignore: cast_nullable_to_non_nullable
as String?,beneficiaryName: freezed == beneficiaryName ? _self.beneficiaryName : beneficiaryName // ignore: cast_nullable_to_non_nullable
as String?,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as double,effect: null == effect ? _self.effect : effect // ignore: cast_nullable_to_non_nullable
as double,balanceAfter: null == balanceAfter ? _self.balanceAfter : balanceAfter // ignore: cast_nullable_to_non_nullable
as double,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,marks: null == marks ? _self._marks : marks // ignore: cast_nullable_to_non_nullable
as List<CashExpenseMark>,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
