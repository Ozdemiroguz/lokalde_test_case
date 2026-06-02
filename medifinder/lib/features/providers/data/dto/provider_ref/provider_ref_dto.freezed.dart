// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'provider_ref_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ProviderRefDto {

@JsonKey(defaultValue: '') String get id;@JsonKey(defaultValue: '') String get name;@JsonKey(unknownEnumValue: ProviderKind.person) ProviderKind get kind; ProviderCategory? get specialty; OrganizationType? get orgType; String? get city; String? get photoUrl;
/// Create a copy of ProviderRefDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProviderRefDtoCopyWith<ProviderRefDto> get copyWith => _$ProviderRefDtoCopyWithImpl<ProviderRefDto>(this as ProviderRefDto, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProviderRefDto&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.specialty, specialty) || other.specialty == specialty)&&(identical(other.orgType, orgType) || other.orgType == orgType)&&(identical(other.city, city) || other.city == city)&&(identical(other.photoUrl, photoUrl) || other.photoUrl == photoUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,kind,specialty,orgType,city,photoUrl);

@override
String toString() {
  return 'ProviderRefDto(id: $id, name: $name, kind: $kind, specialty: $specialty, orgType: $orgType, city: $city, photoUrl: $photoUrl)';
}


}

/// @nodoc
abstract mixin class $ProviderRefDtoCopyWith<$Res>  {
  factory $ProviderRefDtoCopyWith(ProviderRefDto value, $Res Function(ProviderRefDto) _then) = _$ProviderRefDtoCopyWithImpl;
@useResult
$Res call({
@JsonKey(defaultValue: '') String id,@JsonKey(defaultValue: '') String name,@JsonKey(unknownEnumValue: ProviderKind.person) ProviderKind kind, ProviderCategory? specialty, OrganizationType? orgType, String? city, String? photoUrl
});




}
/// @nodoc
class _$ProviderRefDtoCopyWithImpl<$Res>
    implements $ProviderRefDtoCopyWith<$Res> {
  _$ProviderRefDtoCopyWithImpl(this._self, this._then);

  final ProviderRefDto _self;
  final $Res Function(ProviderRefDto) _then;

/// Create a copy of ProviderRefDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? kind = null,Object? specialty = freezed,Object? orgType = freezed,Object? city = freezed,Object? photoUrl = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as ProviderKind,specialty: freezed == specialty ? _self.specialty : specialty // ignore: cast_nullable_to_non_nullable
as ProviderCategory?,orgType: freezed == orgType ? _self.orgType : orgType // ignore: cast_nullable_to_non_nullable
as OrganizationType?,city: freezed == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String?,photoUrl: freezed == photoUrl ? _self.photoUrl : photoUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ProviderRefDto].
extension ProviderRefDtoPatterns on ProviderRefDto {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProviderRefDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProviderRefDto() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProviderRefDto value)  $default,){
final _that = this;
switch (_that) {
case _ProviderRefDto():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProviderRefDto value)?  $default,){
final _that = this;
switch (_that) {
case _ProviderRefDto() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: '')  String id, @JsonKey(defaultValue: '')  String name, @JsonKey(unknownEnumValue: ProviderKind.person)  ProviderKind kind,  ProviderCategory? specialty,  OrganizationType? orgType,  String? city,  String? photoUrl)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProviderRefDto() when $default != null:
return $default(_that.id,_that.name,_that.kind,_that.specialty,_that.orgType,_that.city,_that.photoUrl);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: '')  String id, @JsonKey(defaultValue: '')  String name, @JsonKey(unknownEnumValue: ProviderKind.person)  ProviderKind kind,  ProviderCategory? specialty,  OrganizationType? orgType,  String? city,  String? photoUrl)  $default,) {final _that = this;
switch (_that) {
case _ProviderRefDto():
return $default(_that.id,_that.name,_that.kind,_that.specialty,_that.orgType,_that.city,_that.photoUrl);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(defaultValue: '')  String id, @JsonKey(defaultValue: '')  String name, @JsonKey(unknownEnumValue: ProviderKind.person)  ProviderKind kind,  ProviderCategory? specialty,  OrganizationType? orgType,  String? city,  String? photoUrl)?  $default,) {final _that = this;
switch (_that) {
case _ProviderRefDto() when $default != null:
return $default(_that.id,_that.name,_that.kind,_that.specialty,_that.orgType,_that.city,_that.photoUrl);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _ProviderRefDto extends ProviderRefDto {
  const _ProviderRefDto({@JsonKey(defaultValue: '') required this.id, @JsonKey(defaultValue: '') required this.name, @JsonKey(unknownEnumValue: ProviderKind.person) this.kind = ProviderKind.person, this.specialty, this.orgType, this.city, this.photoUrl}): super._();
  factory _ProviderRefDto.fromJson(Map<String, dynamic> json) => _$ProviderRefDtoFromJson(json);

@override@JsonKey(defaultValue: '') final  String id;
@override@JsonKey(defaultValue: '') final  String name;
@override@JsonKey(unknownEnumValue: ProviderKind.person) final  ProviderKind kind;
@override final  ProviderCategory? specialty;
@override final  OrganizationType? orgType;
@override final  String? city;
@override final  String? photoUrl;

/// Create a copy of ProviderRefDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProviderRefDtoCopyWith<_ProviderRefDto> get copyWith => __$ProviderRefDtoCopyWithImpl<_ProviderRefDto>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProviderRefDto&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.specialty, specialty) || other.specialty == specialty)&&(identical(other.orgType, orgType) || other.orgType == orgType)&&(identical(other.city, city) || other.city == city)&&(identical(other.photoUrl, photoUrl) || other.photoUrl == photoUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,kind,specialty,orgType,city,photoUrl);

@override
String toString() {
  return 'ProviderRefDto(id: $id, name: $name, kind: $kind, specialty: $specialty, orgType: $orgType, city: $city, photoUrl: $photoUrl)';
}


}

/// @nodoc
abstract mixin class _$ProviderRefDtoCopyWith<$Res> implements $ProviderRefDtoCopyWith<$Res> {
  factory _$ProviderRefDtoCopyWith(_ProviderRefDto value, $Res Function(_ProviderRefDto) _then) = __$ProviderRefDtoCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(defaultValue: '') String id,@JsonKey(defaultValue: '') String name,@JsonKey(unknownEnumValue: ProviderKind.person) ProviderKind kind, ProviderCategory? specialty, OrganizationType? orgType, String? city, String? photoUrl
});




}
/// @nodoc
class __$ProviderRefDtoCopyWithImpl<$Res>
    implements _$ProviderRefDtoCopyWith<$Res> {
  __$ProviderRefDtoCopyWithImpl(this._self, this._then);

  final _ProviderRefDto _self;
  final $Res Function(_ProviderRefDto) _then;

/// Create a copy of ProviderRefDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? kind = null,Object? specialty = freezed,Object? orgType = freezed,Object? city = freezed,Object? photoUrl = freezed,}) {
  return _then(_ProviderRefDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as ProviderKind,specialty: freezed == specialty ? _self.specialty : specialty // ignore: cast_nullable_to_non_nullable
as ProviderCategory?,orgType: freezed == orgType ? _self.orgType : orgType // ignore: cast_nullable_to_non_nullable
as OrganizationType?,city: freezed == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String?,photoUrl: freezed == photoUrl ? _self.photoUrl : photoUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
