// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'myinstants_search_controller.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$MyInstantsSearchState implements DiagnosticableTreeMixin {

 List<MyInstantsSound> get results; bool get isSearching; String? get currentlyPreviewingUrl; Map<String, bool> get downloadingUrls;
/// Create a copy of MyInstantsSearchState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MyInstantsSearchStateCopyWith<MyInstantsSearchState> get copyWith => _$MyInstantsSearchStateCopyWithImpl<MyInstantsSearchState>(this as MyInstantsSearchState, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'MyInstantsSearchState'))
    ..add(DiagnosticsProperty('results', results))..add(DiagnosticsProperty('isSearching', isSearching))..add(DiagnosticsProperty('currentlyPreviewingUrl', currentlyPreviewingUrl))..add(DiagnosticsProperty('downloadingUrls', downloadingUrls));
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MyInstantsSearchState&&const DeepCollectionEquality().equals(other.results, results)&&(identical(other.isSearching, isSearching) || other.isSearching == isSearching)&&(identical(other.currentlyPreviewingUrl, currentlyPreviewingUrl) || other.currentlyPreviewingUrl == currentlyPreviewingUrl)&&const DeepCollectionEquality().equals(other.downloadingUrls, downloadingUrls));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(results),isSearching,currentlyPreviewingUrl,const DeepCollectionEquality().hash(downloadingUrls));

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'MyInstantsSearchState(results: $results, isSearching: $isSearching, currentlyPreviewingUrl: $currentlyPreviewingUrl, downloadingUrls: $downloadingUrls)';
}


}

/// @nodoc
abstract mixin class $MyInstantsSearchStateCopyWith<$Res>  {
  factory $MyInstantsSearchStateCopyWith(MyInstantsSearchState value, $Res Function(MyInstantsSearchState) _then) = _$MyInstantsSearchStateCopyWithImpl;
@useResult
$Res call({
 List<MyInstantsSound> results, bool isSearching, String? currentlyPreviewingUrl, Map<String, bool> downloadingUrls
});




}
/// @nodoc
class _$MyInstantsSearchStateCopyWithImpl<$Res>
    implements $MyInstantsSearchStateCopyWith<$Res> {
  _$MyInstantsSearchStateCopyWithImpl(this._self, this._then);

  final MyInstantsSearchState _self;
  final $Res Function(MyInstantsSearchState) _then;

/// Create a copy of MyInstantsSearchState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? results = null,Object? isSearching = null,Object? currentlyPreviewingUrl = freezed,Object? downloadingUrls = null,}) {
  return _then(_self.copyWith(
results: null == results ? _self.results : results // ignore: cast_nullable_to_non_nullable
as List<MyInstantsSound>,isSearching: null == isSearching ? _self.isSearching : isSearching // ignore: cast_nullable_to_non_nullable
as bool,currentlyPreviewingUrl: freezed == currentlyPreviewingUrl ? _self.currentlyPreviewingUrl : currentlyPreviewingUrl // ignore: cast_nullable_to_non_nullable
as String?,downloadingUrls: null == downloadingUrls ? _self.downloadingUrls : downloadingUrls // ignore: cast_nullable_to_non_nullable
as Map<String, bool>,
  ));
}

}


/// Adds pattern-matching-related methods to [MyInstantsSearchState].
extension MyInstantsSearchStatePatterns on MyInstantsSearchState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MyInstantsSearchState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MyInstantsSearchState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MyInstantsSearchState value)  $default,){
final _that = this;
switch (_that) {
case _MyInstantsSearchState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MyInstantsSearchState value)?  $default,){
final _that = this;
switch (_that) {
case _MyInstantsSearchState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<MyInstantsSound> results,  bool isSearching,  String? currentlyPreviewingUrl,  Map<String, bool> downloadingUrls)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MyInstantsSearchState() when $default != null:
return $default(_that.results,_that.isSearching,_that.currentlyPreviewingUrl,_that.downloadingUrls);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<MyInstantsSound> results,  bool isSearching,  String? currentlyPreviewingUrl,  Map<String, bool> downloadingUrls)  $default,) {final _that = this;
switch (_that) {
case _MyInstantsSearchState():
return $default(_that.results,_that.isSearching,_that.currentlyPreviewingUrl,_that.downloadingUrls);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<MyInstantsSound> results,  bool isSearching,  String? currentlyPreviewingUrl,  Map<String, bool> downloadingUrls)?  $default,) {final _that = this;
switch (_that) {
case _MyInstantsSearchState() when $default != null:
return $default(_that.results,_that.isSearching,_that.currentlyPreviewingUrl,_that.downloadingUrls);case _:
  return null;

}
}

}

/// @nodoc


class _MyInstantsSearchState with DiagnosticableTreeMixin implements MyInstantsSearchState {
  const _MyInstantsSearchState({final  List<MyInstantsSound> results = const [], this.isSearching = false, this.currentlyPreviewingUrl, final  Map<String, bool> downloadingUrls = const {}}): _results = results,_downloadingUrls = downloadingUrls;
  

 final  List<MyInstantsSound> _results;
@override@JsonKey() List<MyInstantsSound> get results {
  if (_results is EqualUnmodifiableListView) return _results;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_results);
}

@override@JsonKey() final  bool isSearching;
@override final  String? currentlyPreviewingUrl;
 final  Map<String, bool> _downloadingUrls;
@override@JsonKey() Map<String, bool> get downloadingUrls {
  if (_downloadingUrls is EqualUnmodifiableMapView) return _downloadingUrls;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_downloadingUrls);
}


/// Create a copy of MyInstantsSearchState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MyInstantsSearchStateCopyWith<_MyInstantsSearchState> get copyWith => __$MyInstantsSearchStateCopyWithImpl<_MyInstantsSearchState>(this, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'MyInstantsSearchState'))
    ..add(DiagnosticsProperty('results', results))..add(DiagnosticsProperty('isSearching', isSearching))..add(DiagnosticsProperty('currentlyPreviewingUrl', currentlyPreviewingUrl))..add(DiagnosticsProperty('downloadingUrls', downloadingUrls));
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MyInstantsSearchState&&const DeepCollectionEquality().equals(other._results, _results)&&(identical(other.isSearching, isSearching) || other.isSearching == isSearching)&&(identical(other.currentlyPreviewingUrl, currentlyPreviewingUrl) || other.currentlyPreviewingUrl == currentlyPreviewingUrl)&&const DeepCollectionEquality().equals(other._downloadingUrls, _downloadingUrls));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_results),isSearching,currentlyPreviewingUrl,const DeepCollectionEquality().hash(_downloadingUrls));

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'MyInstantsSearchState(results: $results, isSearching: $isSearching, currentlyPreviewingUrl: $currentlyPreviewingUrl, downloadingUrls: $downloadingUrls)';
}


}

/// @nodoc
abstract mixin class _$MyInstantsSearchStateCopyWith<$Res> implements $MyInstantsSearchStateCopyWith<$Res> {
  factory _$MyInstantsSearchStateCopyWith(_MyInstantsSearchState value, $Res Function(_MyInstantsSearchState) _then) = __$MyInstantsSearchStateCopyWithImpl;
@override @useResult
$Res call({
 List<MyInstantsSound> results, bool isSearching, String? currentlyPreviewingUrl, Map<String, bool> downloadingUrls
});




}
/// @nodoc
class __$MyInstantsSearchStateCopyWithImpl<$Res>
    implements _$MyInstantsSearchStateCopyWith<$Res> {
  __$MyInstantsSearchStateCopyWithImpl(this._self, this._then);

  final _MyInstantsSearchState _self;
  final $Res Function(_MyInstantsSearchState) _then;

/// Create a copy of MyInstantsSearchState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? results = null,Object? isSearching = null,Object? currentlyPreviewingUrl = freezed,Object? downloadingUrls = null,}) {
  return _then(_MyInstantsSearchState(
results: null == results ? _self._results : results // ignore: cast_nullable_to_non_nullable
as List<MyInstantsSound>,isSearching: null == isSearching ? _self.isSearching : isSearching // ignore: cast_nullable_to_non_nullable
as bool,currentlyPreviewingUrl: freezed == currentlyPreviewingUrl ? _self.currentlyPreviewingUrl : currentlyPreviewingUrl // ignore: cast_nullable_to_non_nullable
as String?,downloadingUrls: null == downloadingUrls ? _self._downloadingUrls : downloadingUrls // ignore: cast_nullable_to_non_nullable
as Map<String, bool>,
  ));
}


}

// dart format on
