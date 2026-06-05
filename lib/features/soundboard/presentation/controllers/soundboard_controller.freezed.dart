// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'soundboard_controller.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SoundboardState {

 List<SoundItem> get sounds; Set<String> get categories; String get selectedCategory; String get searchQuery; bool get isLoading;
/// Create a copy of SoundboardState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SoundboardStateCopyWith<SoundboardState> get copyWith => _$SoundboardStateCopyWithImpl<SoundboardState>(this as SoundboardState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SoundboardState&&const DeepCollectionEquality().equals(other.sounds, sounds)&&const DeepCollectionEquality().equals(other.categories, categories)&&(identical(other.selectedCategory, selectedCategory) || other.selectedCategory == selectedCategory)&&(identical(other.searchQuery, searchQuery) || other.searchQuery == searchQuery)&&(identical(other.isLoading, isLoading) || other.isLoading == isLoading));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(sounds),const DeepCollectionEquality().hash(categories),selectedCategory,searchQuery,isLoading);

@override
String toString() {
  return 'SoundboardState(sounds: $sounds, categories: $categories, selectedCategory: $selectedCategory, searchQuery: $searchQuery, isLoading: $isLoading)';
}


}

/// @nodoc
abstract mixin class $SoundboardStateCopyWith<$Res>  {
  factory $SoundboardStateCopyWith(SoundboardState value, $Res Function(SoundboardState) _then) = _$SoundboardStateCopyWithImpl;
@useResult
$Res call({
 List<SoundItem> sounds, Set<String> categories, String selectedCategory, String searchQuery, bool isLoading
});




}
/// @nodoc
class _$SoundboardStateCopyWithImpl<$Res>
    implements $SoundboardStateCopyWith<$Res> {
  _$SoundboardStateCopyWithImpl(this._self, this._then);

  final SoundboardState _self;
  final $Res Function(SoundboardState) _then;

/// Create a copy of SoundboardState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? sounds = null,Object? categories = null,Object? selectedCategory = null,Object? searchQuery = null,Object? isLoading = null,}) {
  return _then(_self.copyWith(
sounds: null == sounds ? _self.sounds : sounds // ignore: cast_nullable_to_non_nullable
as List<SoundItem>,categories: null == categories ? _self.categories : categories // ignore: cast_nullable_to_non_nullable
as Set<String>,selectedCategory: null == selectedCategory ? _self.selectedCategory : selectedCategory // ignore: cast_nullable_to_non_nullable
as String,searchQuery: null == searchQuery ? _self.searchQuery : searchQuery // ignore: cast_nullable_to_non_nullable
as String,isLoading: null == isLoading ? _self.isLoading : isLoading // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [SoundboardState].
extension SoundboardStatePatterns on SoundboardState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SoundboardState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SoundboardState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SoundboardState value)  $default,){
final _that = this;
switch (_that) {
case _SoundboardState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SoundboardState value)?  $default,){
final _that = this;
switch (_that) {
case _SoundboardState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<SoundItem> sounds,  Set<String> categories,  String selectedCategory,  String searchQuery,  bool isLoading)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SoundboardState() when $default != null:
return $default(_that.sounds,_that.categories,_that.selectedCategory,_that.searchQuery,_that.isLoading);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<SoundItem> sounds,  Set<String> categories,  String selectedCategory,  String searchQuery,  bool isLoading)  $default,) {final _that = this;
switch (_that) {
case _SoundboardState():
return $default(_that.sounds,_that.categories,_that.selectedCategory,_that.searchQuery,_that.isLoading);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<SoundItem> sounds,  Set<String> categories,  String selectedCategory,  String searchQuery,  bool isLoading)?  $default,) {final _that = this;
switch (_that) {
case _SoundboardState() when $default != null:
return $default(_that.sounds,_that.categories,_that.selectedCategory,_that.searchQuery,_that.isLoading);case _:
  return null;

}
}

}

/// @nodoc


class _SoundboardState implements SoundboardState {
  const _SoundboardState({final  List<SoundItem> sounds = const [], final  Set<String> categories = const {'All'}, this.selectedCategory = 'All', this.searchQuery = '', this.isLoading = false}): _sounds = sounds,_categories = categories;
  

 final  List<SoundItem> _sounds;
@override@JsonKey() List<SoundItem> get sounds {
  if (_sounds is EqualUnmodifiableListView) return _sounds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_sounds);
}

 final  Set<String> _categories;
@override@JsonKey() Set<String> get categories {
  if (_categories is EqualUnmodifiableSetView) return _categories;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_categories);
}

@override@JsonKey() final  String selectedCategory;
@override@JsonKey() final  String searchQuery;
@override@JsonKey() final  bool isLoading;

/// Create a copy of SoundboardState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SoundboardStateCopyWith<_SoundboardState> get copyWith => __$SoundboardStateCopyWithImpl<_SoundboardState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SoundboardState&&const DeepCollectionEquality().equals(other._sounds, _sounds)&&const DeepCollectionEquality().equals(other._categories, _categories)&&(identical(other.selectedCategory, selectedCategory) || other.selectedCategory == selectedCategory)&&(identical(other.searchQuery, searchQuery) || other.searchQuery == searchQuery)&&(identical(other.isLoading, isLoading) || other.isLoading == isLoading));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_sounds),const DeepCollectionEquality().hash(_categories),selectedCategory,searchQuery,isLoading);

@override
String toString() {
  return 'SoundboardState(sounds: $sounds, categories: $categories, selectedCategory: $selectedCategory, searchQuery: $searchQuery, isLoading: $isLoading)';
}


}

/// @nodoc
abstract mixin class _$SoundboardStateCopyWith<$Res> implements $SoundboardStateCopyWith<$Res> {
  factory _$SoundboardStateCopyWith(_SoundboardState value, $Res Function(_SoundboardState) _then) = __$SoundboardStateCopyWithImpl;
@override @useResult
$Res call({
 List<SoundItem> sounds, Set<String> categories, String selectedCategory, String searchQuery, bool isLoading
});




}
/// @nodoc
class __$SoundboardStateCopyWithImpl<$Res>
    implements _$SoundboardStateCopyWith<$Res> {
  __$SoundboardStateCopyWithImpl(this._self, this._then);

  final _SoundboardState _self;
  final $Res Function(_SoundboardState) _then;

/// Create a copy of SoundboardState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? sounds = null,Object? categories = null,Object? selectedCategory = null,Object? searchQuery = null,Object? isLoading = null,}) {
  return _then(_SoundboardState(
sounds: null == sounds ? _self._sounds : sounds // ignore: cast_nullable_to_non_nullable
as List<SoundItem>,categories: null == categories ? _self._categories : categories // ignore: cast_nullable_to_non_nullable
as Set<String>,selectedCategory: null == selectedCategory ? _self.selectedCategory : selectedCategory // ignore: cast_nullable_to_non_nullable
as String,searchQuery: null == searchQuery ? _self.searchQuery : searchQuery // ignore: cast_nullable_to_non_nullable
as String,isLoading: null == isLoading ? _self.isLoading : isLoading // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
