// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'paginated_response_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PaginatedResponseDto {

 List<ProviderDto> get items; PaginationMetaDto get pagination;
/// Create a copy of PaginatedResponseDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PaginatedResponseDtoCopyWith<PaginatedResponseDto> get copyWith => _$PaginatedResponseDtoCopyWithImpl<PaginatedResponseDto>(this as PaginatedResponseDto, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PaginatedResponseDto&&const DeepCollectionEquality().equals(other.items, items)&&(identical(other.pagination, pagination) || other.pagination == pagination));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(items),pagination);

@override
String toString() {
  return 'PaginatedResponseDto(items: $items, pagination: $pagination)';
}


}

/// @nodoc
abstract mixin class $PaginatedResponseDtoCopyWith<$Res>  {
  factory $PaginatedResponseDtoCopyWith(PaginatedResponseDto value, $Res Function(PaginatedResponseDto) _then) = _$PaginatedResponseDtoCopyWithImpl;
@useResult
$Res call({
 List<ProviderDto> items, PaginationMetaDto pagination
});


$PaginationMetaDtoCopyWith<$Res> get pagination;

}
/// @nodoc
class _$PaginatedResponseDtoCopyWithImpl<$Res>
    implements $PaginatedResponseDtoCopyWith<$Res> {
  _$PaginatedResponseDtoCopyWithImpl(this._self, this._then);

  final PaginatedResponseDto _self;
  final $Res Function(PaginatedResponseDto) _then;

/// Create a copy of PaginatedResponseDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? items = null,Object? pagination = null,}) {
  return _then(_self.copyWith(
items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<ProviderDto>,pagination: null == pagination ? _self.pagination : pagination // ignore: cast_nullable_to_non_nullable
as PaginationMetaDto,
  ));
}
/// Create a copy of PaginatedResponseDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PaginationMetaDtoCopyWith<$Res> get pagination {
  
  return $PaginationMetaDtoCopyWith<$Res>(_self.pagination, (value) {
    return _then(_self.copyWith(pagination: value));
  });
}
}


/// Adds pattern-matching-related methods to [PaginatedResponseDto].
extension PaginatedResponseDtoPatterns on PaginatedResponseDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PaginatedResponseDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PaginatedResponseDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PaginatedResponseDto value)  $default,){
final _that = this;
switch (_that) {
case _PaginatedResponseDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PaginatedResponseDto value)?  $default,){
final _that = this;
switch (_that) {
case _PaginatedResponseDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<ProviderDto> items,  PaginationMetaDto pagination)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PaginatedResponseDto() when $default != null:
return $default(_that.items,_that.pagination);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<ProviderDto> items,  PaginationMetaDto pagination)  $default,) {final _that = this;
switch (_that) {
case _PaginatedResponseDto():
return $default(_that.items,_that.pagination);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<ProviderDto> items,  PaginationMetaDto pagination)?  $default,) {final _that = this;
switch (_that) {
case _PaginatedResponseDto() when $default != null:
return $default(_that.items,_that.pagination);case _:
  return null;

}
}

}

/// @nodoc


class _PaginatedResponseDto extends PaginatedResponseDto {
  const _PaginatedResponseDto({required final  List<ProviderDto> items, required this.pagination}): _items = items,super._();
  

 final  List<ProviderDto> _items;
@override List<ProviderDto> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

@override final  PaginationMetaDto pagination;

/// Create a copy of PaginatedResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PaginatedResponseDtoCopyWith<_PaginatedResponseDto> get copyWith => __$PaginatedResponseDtoCopyWithImpl<_PaginatedResponseDto>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PaginatedResponseDto&&const DeepCollectionEquality().equals(other._items, _items)&&(identical(other.pagination, pagination) || other.pagination == pagination));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_items),pagination);

@override
String toString() {
  return 'PaginatedResponseDto(items: $items, pagination: $pagination)';
}


}

/// @nodoc
abstract mixin class _$PaginatedResponseDtoCopyWith<$Res> implements $PaginatedResponseDtoCopyWith<$Res> {
  factory _$PaginatedResponseDtoCopyWith(_PaginatedResponseDto value, $Res Function(_PaginatedResponseDto) _then) = __$PaginatedResponseDtoCopyWithImpl;
@override @useResult
$Res call({
 List<ProviderDto> items, PaginationMetaDto pagination
});


@override $PaginationMetaDtoCopyWith<$Res> get pagination;

}
/// @nodoc
class __$PaginatedResponseDtoCopyWithImpl<$Res>
    implements _$PaginatedResponseDtoCopyWith<$Res> {
  __$PaginatedResponseDtoCopyWithImpl(this._self, this._then);

  final _PaginatedResponseDto _self;
  final $Res Function(_PaginatedResponseDto) _then;

/// Create a copy of PaginatedResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? items = null,Object? pagination = null,}) {
  return _then(_PaginatedResponseDto(
items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<ProviderDto>,pagination: null == pagination ? _self.pagination : pagination // ignore: cast_nullable_to_non_nullable
as PaginationMetaDto,
  ));
}

/// Create a copy of PaginatedResponseDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PaginationMetaDtoCopyWith<$Res> get pagination {
  
  return $PaginationMetaDtoCopyWith<$Res>(_self.pagination, (value) {
    return _then(_self.copyWith(pagination: value));
  });
}
}

// dart format on
