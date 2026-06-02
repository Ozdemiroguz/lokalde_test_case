// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'providers_search_request_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ProvidersSearchRequestDto {

 int get page; int get limit; String? get query; String? get country; String? get city; List<String> get categories; String? get kind; double? get minRating; String? get sort;
/// Create a copy of ProvidersSearchRequestDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProvidersSearchRequestDtoCopyWith<ProvidersSearchRequestDto> get copyWith => _$ProvidersSearchRequestDtoCopyWithImpl<ProvidersSearchRequestDto>(this as ProvidersSearchRequestDto, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProvidersSearchRequestDto&&(identical(other.page, page) || other.page == page)&&(identical(other.limit, limit) || other.limit == limit)&&(identical(other.query, query) || other.query == query)&&(identical(other.country, country) || other.country == country)&&(identical(other.city, city) || other.city == city)&&const DeepCollectionEquality().equals(other.categories, categories)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.minRating, minRating) || other.minRating == minRating)&&(identical(other.sort, sort) || other.sort == sort));
}


@override
int get hashCode => Object.hash(runtimeType,page,limit,query,country,city,const DeepCollectionEquality().hash(categories),kind,minRating,sort);

@override
String toString() {
  return 'ProvidersSearchRequestDto(page: $page, limit: $limit, query: $query, country: $country, city: $city, categories: $categories, kind: $kind, minRating: $minRating, sort: $sort)';
}


}

/// @nodoc
abstract mixin class $ProvidersSearchRequestDtoCopyWith<$Res>  {
  factory $ProvidersSearchRequestDtoCopyWith(ProvidersSearchRequestDto value, $Res Function(ProvidersSearchRequestDto) _then) = _$ProvidersSearchRequestDtoCopyWithImpl;
@useResult
$Res call({
 int page, int limit, String? query, String? country, String? city, List<String> categories, String? kind, double? minRating, String? sort
});




}
/// @nodoc
class _$ProvidersSearchRequestDtoCopyWithImpl<$Res>
    implements $ProvidersSearchRequestDtoCopyWith<$Res> {
  _$ProvidersSearchRequestDtoCopyWithImpl(this._self, this._then);

  final ProvidersSearchRequestDto _self;
  final $Res Function(ProvidersSearchRequestDto) _then;

/// Create a copy of ProvidersSearchRequestDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? page = null,Object? limit = null,Object? query = freezed,Object? country = freezed,Object? city = freezed,Object? categories = null,Object? kind = freezed,Object? minRating = freezed,Object? sort = freezed,}) {
  return _then(_self.copyWith(
page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,limit: null == limit ? _self.limit : limit // ignore: cast_nullable_to_non_nullable
as int,query: freezed == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String?,country: freezed == country ? _self.country : country // ignore: cast_nullable_to_non_nullable
as String?,city: freezed == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String?,categories: null == categories ? _self.categories : categories // ignore: cast_nullable_to_non_nullable
as List<String>,kind: freezed == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as String?,minRating: freezed == minRating ? _self.minRating : minRating // ignore: cast_nullable_to_non_nullable
as double?,sort: freezed == sort ? _self.sort : sort // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ProvidersSearchRequestDto].
extension ProvidersSearchRequestDtoPatterns on ProvidersSearchRequestDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProvidersSearchRequestDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProvidersSearchRequestDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProvidersSearchRequestDto value)  $default,){
final _that = this;
switch (_that) {
case _ProvidersSearchRequestDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProvidersSearchRequestDto value)?  $default,){
final _that = this;
switch (_that) {
case _ProvidersSearchRequestDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int page,  int limit,  String? query,  String? country,  String? city,  List<String> categories,  String? kind,  double? minRating,  String? sort)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProvidersSearchRequestDto() when $default != null:
return $default(_that.page,_that.limit,_that.query,_that.country,_that.city,_that.categories,_that.kind,_that.minRating,_that.sort);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int page,  int limit,  String? query,  String? country,  String? city,  List<String> categories,  String? kind,  double? minRating,  String? sort)  $default,) {final _that = this;
switch (_that) {
case _ProvidersSearchRequestDto():
return $default(_that.page,_that.limit,_that.query,_that.country,_that.city,_that.categories,_that.kind,_that.minRating,_that.sort);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int page,  int limit,  String? query,  String? country,  String? city,  List<String> categories,  String? kind,  double? minRating,  String? sort)?  $default,) {final _that = this;
switch (_that) {
case _ProvidersSearchRequestDto() when $default != null:
return $default(_that.page,_that.limit,_that.query,_that.country,_that.city,_that.categories,_that.kind,_that.minRating,_that.sort);case _:
  return null;

}
}

}

/// @nodoc


class _ProvidersSearchRequestDto extends ProvidersSearchRequestDto {
  const _ProvidersSearchRequestDto({required this.page, required this.limit, this.query, this.country, this.city, final  List<String> categories = const <String>[], this.kind, this.minRating, this.sort}): _categories = categories,super._();
  

@override final  int page;
@override final  int limit;
@override final  String? query;
@override final  String? country;
@override final  String? city;
 final  List<String> _categories;
@override@JsonKey() List<String> get categories {
  if (_categories is EqualUnmodifiableListView) return _categories;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_categories);
}

@override final  String? kind;
@override final  double? minRating;
@override final  String? sort;

/// Create a copy of ProvidersSearchRequestDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProvidersSearchRequestDtoCopyWith<_ProvidersSearchRequestDto> get copyWith => __$ProvidersSearchRequestDtoCopyWithImpl<_ProvidersSearchRequestDto>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProvidersSearchRequestDto&&(identical(other.page, page) || other.page == page)&&(identical(other.limit, limit) || other.limit == limit)&&(identical(other.query, query) || other.query == query)&&(identical(other.country, country) || other.country == country)&&(identical(other.city, city) || other.city == city)&&const DeepCollectionEquality().equals(other._categories, _categories)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.minRating, minRating) || other.minRating == minRating)&&(identical(other.sort, sort) || other.sort == sort));
}


@override
int get hashCode => Object.hash(runtimeType,page,limit,query,country,city,const DeepCollectionEquality().hash(_categories),kind,minRating,sort);

@override
String toString() {
  return 'ProvidersSearchRequestDto(page: $page, limit: $limit, query: $query, country: $country, city: $city, categories: $categories, kind: $kind, minRating: $minRating, sort: $sort)';
}


}

/// @nodoc
abstract mixin class _$ProvidersSearchRequestDtoCopyWith<$Res> implements $ProvidersSearchRequestDtoCopyWith<$Res> {
  factory _$ProvidersSearchRequestDtoCopyWith(_ProvidersSearchRequestDto value, $Res Function(_ProvidersSearchRequestDto) _then) = __$ProvidersSearchRequestDtoCopyWithImpl;
@override @useResult
$Res call({
 int page, int limit, String? query, String? country, String? city, List<String> categories, String? kind, double? minRating, String? sort
});




}
/// @nodoc
class __$ProvidersSearchRequestDtoCopyWithImpl<$Res>
    implements _$ProvidersSearchRequestDtoCopyWith<$Res> {
  __$ProvidersSearchRequestDtoCopyWithImpl(this._self, this._then);

  final _ProvidersSearchRequestDto _self;
  final $Res Function(_ProvidersSearchRequestDto) _then;

/// Create a copy of ProvidersSearchRequestDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? page = null,Object? limit = null,Object? query = freezed,Object? country = freezed,Object? city = freezed,Object? categories = null,Object? kind = freezed,Object? minRating = freezed,Object? sort = freezed,}) {
  return _then(_ProvidersSearchRequestDto(
page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,limit: null == limit ? _self.limit : limit // ignore: cast_nullable_to_non_nullable
as int,query: freezed == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String?,country: freezed == country ? _self.country : country // ignore: cast_nullable_to_non_nullable
as String?,city: freezed == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String?,categories: null == categories ? _self._categories : categories // ignore: cast_nullable_to_non_nullable
as List<String>,kind: freezed == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as String?,minRating: freezed == minRating ? _self.minRating : minRating // ignore: cast_nullable_to_non_nullable
as double?,sort: freezed == sort ? _self.sort : sort // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
