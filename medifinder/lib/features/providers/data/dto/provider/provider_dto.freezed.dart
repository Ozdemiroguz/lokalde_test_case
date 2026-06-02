// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'provider_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ProviderDto {

// Required identity/locator fields; default to '' so a missing key in the
// payload degrades gracefully instead of throwing.
@JsonKey(defaultValue: '') String get id;@JsonKey(defaultValue: '') String get name;@JsonKey(unknownEnumValue: ProviderKind.person) ProviderKind get kind;@JsonKey(defaultValue: '') String get country;@JsonKey(defaultValue: '') String get city;// Doctor-specific.
@JsonKey(unknownEnumValue: ProviderCategory.generalPractice) ProviderCategory? get category; int? get experienceYears; String? get organizationId;@JsonKey(includeToJson: false) ProviderRefDto? get organization; List<String> get services;// Organization-specific.
@JsonKey(unknownEnumValue: OrganizationType.clinic) OrganizationType? get type; List<String> get doctorIds;@JsonKey(includeToJson: false) List<ProviderRefDto> get doctors;@JsonKey(unknownEnumValue: ProviderCategory.generalPractice) List<ProviderCategory> get departments;// Common.
 double? get rating; String? get bio; String? get phone; String? get email; String? get website; String? get address; String? get photoUrl; String? get detailSummary; List<String> get languages; List<String> get acceptedInsurances; List<String> get workingHours;
/// Create a copy of ProviderDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProviderDtoCopyWith<ProviderDto> get copyWith => _$ProviderDtoCopyWithImpl<ProviderDto>(this as ProviderDto, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProviderDto&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.country, country) || other.country == country)&&(identical(other.city, city) || other.city == city)&&(identical(other.category, category) || other.category == category)&&(identical(other.experienceYears, experienceYears) || other.experienceYears == experienceYears)&&(identical(other.organizationId, organizationId) || other.organizationId == organizationId)&&(identical(other.organization, organization) || other.organization == organization)&&const DeepCollectionEquality().equals(other.services, services)&&(identical(other.type, type) || other.type == type)&&const DeepCollectionEquality().equals(other.doctorIds, doctorIds)&&const DeepCollectionEquality().equals(other.doctors, doctors)&&const DeepCollectionEquality().equals(other.departments, departments)&&(identical(other.rating, rating) || other.rating == rating)&&(identical(other.bio, bio) || other.bio == bio)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.email, email) || other.email == email)&&(identical(other.website, website) || other.website == website)&&(identical(other.address, address) || other.address == address)&&(identical(other.photoUrl, photoUrl) || other.photoUrl == photoUrl)&&(identical(other.detailSummary, detailSummary) || other.detailSummary == detailSummary)&&const DeepCollectionEquality().equals(other.languages, languages)&&const DeepCollectionEquality().equals(other.acceptedInsurances, acceptedInsurances)&&const DeepCollectionEquality().equals(other.workingHours, workingHours));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,id,name,kind,country,city,category,experienceYears,organizationId,organization,const DeepCollectionEquality().hash(services),type,const DeepCollectionEquality().hash(doctorIds),const DeepCollectionEquality().hash(doctors),const DeepCollectionEquality().hash(departments),rating,bio,phone,email,website,address,photoUrl,detailSummary,const DeepCollectionEquality().hash(languages),const DeepCollectionEquality().hash(acceptedInsurances),const DeepCollectionEquality().hash(workingHours)]);

@override
String toString() {
  return 'ProviderDto(id: $id, name: $name, kind: $kind, country: $country, city: $city, category: $category, experienceYears: $experienceYears, organizationId: $organizationId, organization: $organization, services: $services, type: $type, doctorIds: $doctorIds, doctors: $doctors, departments: $departments, rating: $rating, bio: $bio, phone: $phone, email: $email, website: $website, address: $address, photoUrl: $photoUrl, detailSummary: $detailSummary, languages: $languages, acceptedInsurances: $acceptedInsurances, workingHours: $workingHours)';
}


}

/// @nodoc
abstract mixin class $ProviderDtoCopyWith<$Res>  {
  factory $ProviderDtoCopyWith(ProviderDto value, $Res Function(ProviderDto) _then) = _$ProviderDtoCopyWithImpl;
@useResult
$Res call({
@JsonKey(defaultValue: '') String id,@JsonKey(defaultValue: '') String name,@JsonKey(unknownEnumValue: ProviderKind.person) ProviderKind kind,@JsonKey(defaultValue: '') String country,@JsonKey(defaultValue: '') String city,@JsonKey(unknownEnumValue: ProviderCategory.generalPractice) ProviderCategory? category, int? experienceYears, String? organizationId,@JsonKey(includeToJson: false) ProviderRefDto? organization, List<String> services,@JsonKey(unknownEnumValue: OrganizationType.clinic) OrganizationType? type, List<String> doctorIds,@JsonKey(includeToJson: false) List<ProviderRefDto> doctors,@JsonKey(unknownEnumValue: ProviderCategory.generalPractice) List<ProviderCategory> departments, double? rating, String? bio, String? phone, String? email, String? website, String? address, String? photoUrl, String? detailSummary, List<String> languages, List<String> acceptedInsurances, List<String> workingHours
});


$ProviderRefDtoCopyWith<$Res>? get organization;

}
/// @nodoc
class _$ProviderDtoCopyWithImpl<$Res>
    implements $ProviderDtoCopyWith<$Res> {
  _$ProviderDtoCopyWithImpl(this._self, this._then);

  final ProviderDto _self;
  final $Res Function(ProviderDto) _then;

/// Create a copy of ProviderDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? kind = null,Object? country = null,Object? city = null,Object? category = freezed,Object? experienceYears = freezed,Object? organizationId = freezed,Object? organization = freezed,Object? services = null,Object? type = freezed,Object? doctorIds = null,Object? doctors = null,Object? departments = null,Object? rating = freezed,Object? bio = freezed,Object? phone = freezed,Object? email = freezed,Object? website = freezed,Object? address = freezed,Object? photoUrl = freezed,Object? detailSummary = freezed,Object? languages = null,Object? acceptedInsurances = null,Object? workingHours = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as ProviderKind,country: null == country ? _self.country : country // ignore: cast_nullable_to_non_nullable
as String,city: null == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as ProviderCategory?,experienceYears: freezed == experienceYears ? _self.experienceYears : experienceYears // ignore: cast_nullable_to_non_nullable
as int?,organizationId: freezed == organizationId ? _self.organizationId : organizationId // ignore: cast_nullable_to_non_nullable
as String?,organization: freezed == organization ? _self.organization : organization // ignore: cast_nullable_to_non_nullable
as ProviderRefDto?,services: null == services ? _self.services : services // ignore: cast_nullable_to_non_nullable
as List<String>,type: freezed == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as OrganizationType?,doctorIds: null == doctorIds ? _self.doctorIds : doctorIds // ignore: cast_nullable_to_non_nullable
as List<String>,doctors: null == doctors ? _self.doctors : doctors // ignore: cast_nullable_to_non_nullable
as List<ProviderRefDto>,departments: null == departments ? _self.departments : departments // ignore: cast_nullable_to_non_nullable
as List<ProviderCategory>,rating: freezed == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as double?,bio: freezed == bio ? _self.bio : bio // ignore: cast_nullable_to_non_nullable
as String?,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,website: freezed == website ? _self.website : website // ignore: cast_nullable_to_non_nullable
as String?,address: freezed == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String?,photoUrl: freezed == photoUrl ? _self.photoUrl : photoUrl // ignore: cast_nullable_to_non_nullable
as String?,detailSummary: freezed == detailSummary ? _self.detailSummary : detailSummary // ignore: cast_nullable_to_non_nullable
as String?,languages: null == languages ? _self.languages : languages // ignore: cast_nullable_to_non_nullable
as List<String>,acceptedInsurances: null == acceptedInsurances ? _self.acceptedInsurances : acceptedInsurances // ignore: cast_nullable_to_non_nullable
as List<String>,workingHours: null == workingHours ? _self.workingHours : workingHours // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}
/// Create a copy of ProviderDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProviderRefDtoCopyWith<$Res>? get organization {
    if (_self.organization == null) {
    return null;
  }

  return $ProviderRefDtoCopyWith<$Res>(_self.organization!, (value) {
    return _then(_self.copyWith(organization: value));
  });
}
}


/// Adds pattern-matching-related methods to [ProviderDto].
extension ProviderDtoPatterns on ProviderDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProviderDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProviderDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProviderDto value)  $default,){
final _that = this;
switch (_that) {
case _ProviderDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProviderDto value)?  $default,){
final _that = this;
switch (_that) {
case _ProviderDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: '')  String id, @JsonKey(defaultValue: '')  String name, @JsonKey(unknownEnumValue: ProviderKind.person)  ProviderKind kind, @JsonKey(defaultValue: '')  String country, @JsonKey(defaultValue: '')  String city, @JsonKey(unknownEnumValue: ProviderCategory.generalPractice)  ProviderCategory? category,  int? experienceYears,  String? organizationId, @JsonKey(includeToJson: false)  ProviderRefDto? organization,  List<String> services, @JsonKey(unknownEnumValue: OrganizationType.clinic)  OrganizationType? type,  List<String> doctorIds, @JsonKey(includeToJson: false)  List<ProviderRefDto> doctors, @JsonKey(unknownEnumValue: ProviderCategory.generalPractice)  List<ProviderCategory> departments,  double? rating,  String? bio,  String? phone,  String? email,  String? website,  String? address,  String? photoUrl,  String? detailSummary,  List<String> languages,  List<String> acceptedInsurances,  List<String> workingHours)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProviderDto() when $default != null:
return $default(_that.id,_that.name,_that.kind,_that.country,_that.city,_that.category,_that.experienceYears,_that.organizationId,_that.organization,_that.services,_that.type,_that.doctorIds,_that.doctors,_that.departments,_that.rating,_that.bio,_that.phone,_that.email,_that.website,_that.address,_that.photoUrl,_that.detailSummary,_that.languages,_that.acceptedInsurances,_that.workingHours);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: '')  String id, @JsonKey(defaultValue: '')  String name, @JsonKey(unknownEnumValue: ProviderKind.person)  ProviderKind kind, @JsonKey(defaultValue: '')  String country, @JsonKey(defaultValue: '')  String city, @JsonKey(unknownEnumValue: ProviderCategory.generalPractice)  ProviderCategory? category,  int? experienceYears,  String? organizationId, @JsonKey(includeToJson: false)  ProviderRefDto? organization,  List<String> services, @JsonKey(unknownEnumValue: OrganizationType.clinic)  OrganizationType? type,  List<String> doctorIds, @JsonKey(includeToJson: false)  List<ProviderRefDto> doctors, @JsonKey(unknownEnumValue: ProviderCategory.generalPractice)  List<ProviderCategory> departments,  double? rating,  String? bio,  String? phone,  String? email,  String? website,  String? address,  String? photoUrl,  String? detailSummary,  List<String> languages,  List<String> acceptedInsurances,  List<String> workingHours)  $default,) {final _that = this;
switch (_that) {
case _ProviderDto():
return $default(_that.id,_that.name,_that.kind,_that.country,_that.city,_that.category,_that.experienceYears,_that.organizationId,_that.organization,_that.services,_that.type,_that.doctorIds,_that.doctors,_that.departments,_that.rating,_that.bio,_that.phone,_that.email,_that.website,_that.address,_that.photoUrl,_that.detailSummary,_that.languages,_that.acceptedInsurances,_that.workingHours);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(defaultValue: '')  String id, @JsonKey(defaultValue: '')  String name, @JsonKey(unknownEnumValue: ProviderKind.person)  ProviderKind kind, @JsonKey(defaultValue: '')  String country, @JsonKey(defaultValue: '')  String city, @JsonKey(unknownEnumValue: ProviderCategory.generalPractice)  ProviderCategory? category,  int? experienceYears,  String? organizationId, @JsonKey(includeToJson: false)  ProviderRefDto? organization,  List<String> services, @JsonKey(unknownEnumValue: OrganizationType.clinic)  OrganizationType? type,  List<String> doctorIds, @JsonKey(includeToJson: false)  List<ProviderRefDto> doctors, @JsonKey(unknownEnumValue: ProviderCategory.generalPractice)  List<ProviderCategory> departments,  double? rating,  String? bio,  String? phone,  String? email,  String? website,  String? address,  String? photoUrl,  String? detailSummary,  List<String> languages,  List<String> acceptedInsurances,  List<String> workingHours)?  $default,) {final _that = this;
switch (_that) {
case _ProviderDto() when $default != null:
return $default(_that.id,_that.name,_that.kind,_that.country,_that.city,_that.category,_that.experienceYears,_that.organizationId,_that.organization,_that.services,_that.type,_that.doctorIds,_that.doctors,_that.departments,_that.rating,_that.bio,_that.phone,_that.email,_that.website,_that.address,_that.photoUrl,_that.detailSummary,_that.languages,_that.acceptedInsurances,_that.workingHours);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _ProviderDto extends ProviderDto {
  const _ProviderDto({@JsonKey(defaultValue: '') required this.id, @JsonKey(defaultValue: '') required this.name, @JsonKey(unknownEnumValue: ProviderKind.person) this.kind = ProviderKind.person, @JsonKey(defaultValue: '') required this.country, @JsonKey(defaultValue: '') required this.city, @JsonKey(unknownEnumValue: ProviderCategory.generalPractice) this.category, this.experienceYears, this.organizationId, @JsonKey(includeToJson: false) this.organization, final  List<String> services = const <String>[], @JsonKey(unknownEnumValue: OrganizationType.clinic) this.type, final  List<String> doctorIds = const <String>[], @JsonKey(includeToJson: false) final  List<ProviderRefDto> doctors = const <ProviderRefDto>[], @JsonKey(unknownEnumValue: ProviderCategory.generalPractice) final  List<ProviderCategory> departments = const <ProviderCategory>[], this.rating, this.bio, this.phone, this.email, this.website, this.address, this.photoUrl, this.detailSummary, final  List<String> languages = const <String>[], final  List<String> acceptedInsurances = const <String>[], final  List<String> workingHours = const <String>[]}): _services = services,_doctorIds = doctorIds,_doctors = doctors,_departments = departments,_languages = languages,_acceptedInsurances = acceptedInsurances,_workingHours = workingHours,super._();
  factory _ProviderDto.fromJson(Map<String, dynamic> json) => _$ProviderDtoFromJson(json);

// Required identity/locator fields; default to '' so a missing key in the
// payload degrades gracefully instead of throwing.
@override@JsonKey(defaultValue: '') final  String id;
@override@JsonKey(defaultValue: '') final  String name;
@override@JsonKey(unknownEnumValue: ProviderKind.person) final  ProviderKind kind;
@override@JsonKey(defaultValue: '') final  String country;
@override@JsonKey(defaultValue: '') final  String city;
// Doctor-specific.
@override@JsonKey(unknownEnumValue: ProviderCategory.generalPractice) final  ProviderCategory? category;
@override final  int? experienceYears;
@override final  String? organizationId;
@override@JsonKey(includeToJson: false) final  ProviderRefDto? organization;
 final  List<String> _services;
@override@JsonKey() List<String> get services {
  if (_services is EqualUnmodifiableListView) return _services;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_services);
}

// Organization-specific.
@override@JsonKey(unknownEnumValue: OrganizationType.clinic) final  OrganizationType? type;
 final  List<String> _doctorIds;
@override@JsonKey() List<String> get doctorIds {
  if (_doctorIds is EqualUnmodifiableListView) return _doctorIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_doctorIds);
}

 final  List<ProviderRefDto> _doctors;
@override@JsonKey(includeToJson: false) List<ProviderRefDto> get doctors {
  if (_doctors is EqualUnmodifiableListView) return _doctors;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_doctors);
}

 final  List<ProviderCategory> _departments;
@override@JsonKey(unknownEnumValue: ProviderCategory.generalPractice) List<ProviderCategory> get departments {
  if (_departments is EqualUnmodifiableListView) return _departments;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_departments);
}

// Common.
@override final  double? rating;
@override final  String? bio;
@override final  String? phone;
@override final  String? email;
@override final  String? website;
@override final  String? address;
@override final  String? photoUrl;
@override final  String? detailSummary;
 final  List<String> _languages;
@override@JsonKey() List<String> get languages {
  if (_languages is EqualUnmodifiableListView) return _languages;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_languages);
}

 final  List<String> _acceptedInsurances;
@override@JsonKey() List<String> get acceptedInsurances {
  if (_acceptedInsurances is EqualUnmodifiableListView) return _acceptedInsurances;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_acceptedInsurances);
}

 final  List<String> _workingHours;
@override@JsonKey() List<String> get workingHours {
  if (_workingHours is EqualUnmodifiableListView) return _workingHours;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_workingHours);
}


/// Create a copy of ProviderDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProviderDtoCopyWith<_ProviderDto> get copyWith => __$ProviderDtoCopyWithImpl<_ProviderDto>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProviderDto&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.country, country) || other.country == country)&&(identical(other.city, city) || other.city == city)&&(identical(other.category, category) || other.category == category)&&(identical(other.experienceYears, experienceYears) || other.experienceYears == experienceYears)&&(identical(other.organizationId, organizationId) || other.organizationId == organizationId)&&(identical(other.organization, organization) || other.organization == organization)&&const DeepCollectionEquality().equals(other._services, _services)&&(identical(other.type, type) || other.type == type)&&const DeepCollectionEquality().equals(other._doctorIds, _doctorIds)&&const DeepCollectionEquality().equals(other._doctors, _doctors)&&const DeepCollectionEquality().equals(other._departments, _departments)&&(identical(other.rating, rating) || other.rating == rating)&&(identical(other.bio, bio) || other.bio == bio)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.email, email) || other.email == email)&&(identical(other.website, website) || other.website == website)&&(identical(other.address, address) || other.address == address)&&(identical(other.photoUrl, photoUrl) || other.photoUrl == photoUrl)&&(identical(other.detailSummary, detailSummary) || other.detailSummary == detailSummary)&&const DeepCollectionEquality().equals(other._languages, _languages)&&const DeepCollectionEquality().equals(other._acceptedInsurances, _acceptedInsurances)&&const DeepCollectionEquality().equals(other._workingHours, _workingHours));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,id,name,kind,country,city,category,experienceYears,organizationId,organization,const DeepCollectionEquality().hash(_services),type,const DeepCollectionEquality().hash(_doctorIds),const DeepCollectionEquality().hash(_doctors),const DeepCollectionEquality().hash(_departments),rating,bio,phone,email,website,address,photoUrl,detailSummary,const DeepCollectionEquality().hash(_languages),const DeepCollectionEquality().hash(_acceptedInsurances),const DeepCollectionEquality().hash(_workingHours)]);

@override
String toString() {
  return 'ProviderDto(id: $id, name: $name, kind: $kind, country: $country, city: $city, category: $category, experienceYears: $experienceYears, organizationId: $organizationId, organization: $organization, services: $services, type: $type, doctorIds: $doctorIds, doctors: $doctors, departments: $departments, rating: $rating, bio: $bio, phone: $phone, email: $email, website: $website, address: $address, photoUrl: $photoUrl, detailSummary: $detailSummary, languages: $languages, acceptedInsurances: $acceptedInsurances, workingHours: $workingHours)';
}


}

/// @nodoc
abstract mixin class _$ProviderDtoCopyWith<$Res> implements $ProviderDtoCopyWith<$Res> {
  factory _$ProviderDtoCopyWith(_ProviderDto value, $Res Function(_ProviderDto) _then) = __$ProviderDtoCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(defaultValue: '') String id,@JsonKey(defaultValue: '') String name,@JsonKey(unknownEnumValue: ProviderKind.person) ProviderKind kind,@JsonKey(defaultValue: '') String country,@JsonKey(defaultValue: '') String city,@JsonKey(unknownEnumValue: ProviderCategory.generalPractice) ProviderCategory? category, int? experienceYears, String? organizationId,@JsonKey(includeToJson: false) ProviderRefDto? organization, List<String> services,@JsonKey(unknownEnumValue: OrganizationType.clinic) OrganizationType? type, List<String> doctorIds,@JsonKey(includeToJson: false) List<ProviderRefDto> doctors,@JsonKey(unknownEnumValue: ProviderCategory.generalPractice) List<ProviderCategory> departments, double? rating, String? bio, String? phone, String? email, String? website, String? address, String? photoUrl, String? detailSummary, List<String> languages, List<String> acceptedInsurances, List<String> workingHours
});


@override $ProviderRefDtoCopyWith<$Res>? get organization;

}
/// @nodoc
class __$ProviderDtoCopyWithImpl<$Res>
    implements _$ProviderDtoCopyWith<$Res> {
  __$ProviderDtoCopyWithImpl(this._self, this._then);

  final _ProviderDto _self;
  final $Res Function(_ProviderDto) _then;

/// Create a copy of ProviderDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? kind = null,Object? country = null,Object? city = null,Object? category = freezed,Object? experienceYears = freezed,Object? organizationId = freezed,Object? organization = freezed,Object? services = null,Object? type = freezed,Object? doctorIds = null,Object? doctors = null,Object? departments = null,Object? rating = freezed,Object? bio = freezed,Object? phone = freezed,Object? email = freezed,Object? website = freezed,Object? address = freezed,Object? photoUrl = freezed,Object? detailSummary = freezed,Object? languages = null,Object? acceptedInsurances = null,Object? workingHours = null,}) {
  return _then(_ProviderDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as ProviderKind,country: null == country ? _self.country : country // ignore: cast_nullable_to_non_nullable
as String,city: null == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as ProviderCategory?,experienceYears: freezed == experienceYears ? _self.experienceYears : experienceYears // ignore: cast_nullable_to_non_nullable
as int?,organizationId: freezed == organizationId ? _self.organizationId : organizationId // ignore: cast_nullable_to_non_nullable
as String?,organization: freezed == organization ? _self.organization : organization // ignore: cast_nullable_to_non_nullable
as ProviderRefDto?,services: null == services ? _self._services : services // ignore: cast_nullable_to_non_nullable
as List<String>,type: freezed == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as OrganizationType?,doctorIds: null == doctorIds ? _self._doctorIds : doctorIds // ignore: cast_nullable_to_non_nullable
as List<String>,doctors: null == doctors ? _self._doctors : doctors // ignore: cast_nullable_to_non_nullable
as List<ProviderRefDto>,departments: null == departments ? _self._departments : departments // ignore: cast_nullable_to_non_nullable
as List<ProviderCategory>,rating: freezed == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as double?,bio: freezed == bio ? _self.bio : bio // ignore: cast_nullable_to_non_nullable
as String?,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,website: freezed == website ? _self.website : website // ignore: cast_nullable_to_non_nullable
as String?,address: freezed == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String?,photoUrl: freezed == photoUrl ? _self.photoUrl : photoUrl // ignore: cast_nullable_to_non_nullable
as String?,detailSummary: freezed == detailSummary ? _self.detailSummary : detailSummary // ignore: cast_nullable_to_non_nullable
as String?,languages: null == languages ? _self._languages : languages // ignore: cast_nullable_to_non_nullable
as List<String>,acceptedInsurances: null == acceptedInsurances ? _self._acceptedInsurances : acceptedInsurances // ignore: cast_nullable_to_non_nullable
as List<String>,workingHours: null == workingHours ? _self._workingHours : workingHours // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

/// Create a copy of ProviderDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProviderRefDtoCopyWith<$Res>? get organization {
    if (_self.organization == null) {
    return null;
  }

  return $ProviderRefDtoCopyWith<$Res>(_self.organization!, (value) {
    return _then(_self.copyWith(organization: value));
  });
}
}

// dart format on
