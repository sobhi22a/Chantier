// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'lines.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Lines {

 String get id; int get lineNumber; String get number;/// Produit d'une demande : du catalogue (`productId`, `name`) et/ou le nom libre saisi (`freeName`, conserve apres un rattachement).
 Product2 get product; Quantity get quantity;/// Statut d'une demande de materiaux : calcule et change par le serveur seulement (le client ne fixe jamais un statut).
 Status2 get status;
/// Create a copy of Lines
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LinesCopyWith<Lines> get copyWith => _$LinesCopyWithImpl<Lines>(this as Lines, _$identity);

  /// Serializes this Lines to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Lines&&(identical(other.id, id) || other.id == id)&&(identical(other.lineNumber, lineNumber) || other.lineNumber == lineNumber)&&(identical(other.number, number) || other.number == number)&&(identical(other.product, product) || other.product == product)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.status, status) || other.status == status));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,lineNumber,number,product,quantity,status);

@override
String toString() {
  return 'Lines(id: $id, lineNumber: $lineNumber, number: $number, product: $product, quantity: $quantity, status: $status)';
}


}

/// @nodoc
abstract mixin class $LinesCopyWith<$Res>  {
  factory $LinesCopyWith(Lines value, $Res Function(Lines) _then) = _$LinesCopyWithImpl;
@useResult
$Res call({
 String id, int lineNumber, String number, Product2 product, Quantity quantity, Status2 status
});



}
/// @nodoc
class _$LinesCopyWithImpl<$Res>
    implements $LinesCopyWith<$Res> {
  _$LinesCopyWithImpl(this._self, this._then);

  final Lines _self;
  final $Res Function(Lines) _then;

/// Create a copy of Lines
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? lineNumber = null,Object? number = null,Object? product = null,Object? quantity = null,Object? status = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,lineNumber: null == lineNumber ? _self.lineNumber : lineNumber // ignore: cast_nullable_to_non_nullable
as int,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as String,product: null == product ? _self.product : product // ignore: cast_nullable_to_non_nullable
as Product2,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as Quantity,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as Status2,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _Lines implements Lines {
  const _Lines({required this.id, required this.lineNumber, required this.number, required this.product, required this.quantity, required this.status});
  factory _Lines.fromJson(Map<String, dynamic> json) => _$LinesFromJson(json);

@override final  String id;
@override final  int lineNumber;
@override final  String number;
/// Produit d'une demande : du catalogue (`productId`, `name`) et/ou le nom libre saisi (`freeName`, conserve apres un rattachement).
@override final  Product2 product;
@override final  Quantity quantity;
/// Statut d'une demande de materiaux : calcule et change par le serveur seulement (le client ne fixe jamais un statut).
@override final  Status2 status;

/// Create a copy of Lines
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LinesCopyWith<_Lines> get copyWith => __$LinesCopyWithImpl<_Lines>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$LinesToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Lines&&(identical(other.id, id) || other.id == id)&&(identical(other.lineNumber, lineNumber) || other.lineNumber == lineNumber)&&(identical(other.number, number) || other.number == number)&&(identical(other.product, product) || other.product == product)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.status, status) || other.status == status));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,lineNumber,number,product,quantity,status);

@override
String toString() {
  return 'Lines(id: $id, lineNumber: $lineNumber, number: $number, product: $product, quantity: $quantity, status: $status)';
}


}

/// @nodoc
abstract mixin class _$LinesCopyWith<$Res> implements $LinesCopyWith<$Res> {
  factory _$LinesCopyWith(_Lines value, $Res Function(_Lines) _then) = __$LinesCopyWithImpl;
@override @useResult
$Res call({
 String id, int lineNumber, String number, Product2 product, Quantity quantity, Status2 status
});



}
/// @nodoc
class __$LinesCopyWithImpl<$Res>
    implements _$LinesCopyWith<$Res> {
  __$LinesCopyWithImpl(this._self, this._then);

  final _Lines _self;
  final $Res Function(_Lines) _then;

/// Create a copy of Lines
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? lineNumber = null,Object? number = null,Object? product = null,Object? quantity = null,Object? status = null,}) {
  return _then(_Lines(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,lineNumber: null == lineNumber ? _self.lineNumber : lineNumber // ignore: cast_nullable_to_non_nullable
as int,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as String,product: null == product ? _self.product : product // ignore: cast_nullable_to_non_nullable
as Product2,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as Quantity,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as Status2,
  ));
}


}

// dart format on
