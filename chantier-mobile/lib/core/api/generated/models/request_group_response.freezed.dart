// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'request_group_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$RequestGroupResponse {

 String get id; String get number; List<MaterialRequestResponse> get lines; String? get note;
/// Create a copy of RequestGroupResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RequestGroupResponseCopyWith<RequestGroupResponse> get copyWith => _$RequestGroupResponseCopyWithImpl<RequestGroupResponse>(this as RequestGroupResponse, _$identity);

  /// Serializes this RequestGroupResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RequestGroupResponse&&(identical(other.id, id) || other.id == id)&&(identical(other.number, number) || other.number == number)&&const DeepCollectionEquality().equals(other.lines, lines)&&(identical(other.note, note) || other.note == note));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,number,const DeepCollectionEquality().hash(lines),note);

@override
String toString() {
  return 'RequestGroupResponse(id: $id, number: $number, lines: $lines, note: $note)';
}


}

/// @nodoc
abstract mixin class $RequestGroupResponseCopyWith<$Res>  {
  factory $RequestGroupResponseCopyWith(RequestGroupResponse value, $Res Function(RequestGroupResponse) _then) = _$RequestGroupResponseCopyWithImpl;
@useResult
$Res call({
 String id, String number, List<MaterialRequestResponse> lines, String? note
});



}
/// @nodoc
class _$RequestGroupResponseCopyWithImpl<$Res>
    implements $RequestGroupResponseCopyWith<$Res> {
  _$RequestGroupResponseCopyWithImpl(this._self, this._then);

  final RequestGroupResponse _self;
  final $Res Function(RequestGroupResponse) _then;

/// Create a copy of RequestGroupResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? number = null,Object? lines = null,Object? note = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as String,lines: null == lines ? _self.lines : lines // ignore: cast_nullable_to_non_nullable
as List<MaterialRequestResponse>,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _RequestGroupResponse implements RequestGroupResponse {
  const _RequestGroupResponse({required this.id, required this.number, required final  List<MaterialRequestResponse> lines, this.note}): _lines = lines;
  factory _RequestGroupResponse.fromJson(Map<String, dynamic> json) => _$RequestGroupResponseFromJson(json);

@override final  String id;
@override final  String number;
 final  List<MaterialRequestResponse> _lines;
@override List<MaterialRequestResponse> get lines {
  if (_lines is EqualUnmodifiableListView) return _lines;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_lines);
}

@override final  String? note;

/// Create a copy of RequestGroupResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RequestGroupResponseCopyWith<_RequestGroupResponse> get copyWith => __$RequestGroupResponseCopyWithImpl<_RequestGroupResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RequestGroupResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _RequestGroupResponse&&(identical(other.id, id) || other.id == id)&&(identical(other.number, number) || other.number == number)&&const DeepCollectionEquality().equals(other._lines, _lines)&&(identical(other.note, note) || other.note == note));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,number,const DeepCollectionEquality().hash(_lines),note);

@override
String toString() {
  return 'RequestGroupResponse(id: $id, number: $number, lines: $lines, note: $note)';
}


}

/// @nodoc
abstract mixin class _$RequestGroupResponseCopyWith<$Res> implements $RequestGroupResponseCopyWith<$Res> {
  factory _$RequestGroupResponseCopyWith(_RequestGroupResponse value, $Res Function(_RequestGroupResponse) _then) = __$RequestGroupResponseCopyWithImpl;
@override @useResult
$Res call({
 String id, String number, List<MaterialRequestResponse> lines, String? note
});



}
/// @nodoc
class __$RequestGroupResponseCopyWithImpl<$Res>
    implements _$RequestGroupResponseCopyWith<$Res> {
  __$RequestGroupResponseCopyWithImpl(this._self, this._then);

  final _RequestGroupResponse _self;
  final $Res Function(_RequestGroupResponse) _then;

/// Create a copy of RequestGroupResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? number = null,Object? lines = null,Object? note = freezed,}) {
  return _then(_RequestGroupResponse(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as String,lines: null == lines ? _self._lines : lines // ignore: cast_nullable_to_non_nullable
as List<MaterialRequestResponse>,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
