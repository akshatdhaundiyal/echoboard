// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'audio_playback_controller.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AudioPlaybackState implements DiagnosticableTreeMixin {

 Set<String> get activeSoundIds; bool get isSoloMode;
/// Create a copy of AudioPlaybackState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AudioPlaybackStateCopyWith<AudioPlaybackState> get copyWith => _$AudioPlaybackStateCopyWithImpl<AudioPlaybackState>(this as AudioPlaybackState, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'AudioPlaybackState'))
    ..add(DiagnosticsProperty('activeSoundIds', activeSoundIds))..add(DiagnosticsProperty('isSoloMode', isSoloMode));
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AudioPlaybackState&&const DeepCollectionEquality().equals(other.activeSoundIds, activeSoundIds)&&(identical(other.isSoloMode, isSoloMode) || other.isSoloMode == isSoloMode));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(activeSoundIds),isSoloMode);

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'AudioPlaybackState(activeSoundIds: $activeSoundIds, isSoloMode: $isSoloMode)';
}


}

/// @nodoc
abstract mixin class $AudioPlaybackStateCopyWith<$Res>  {
  factory $AudioPlaybackStateCopyWith(AudioPlaybackState value, $Res Function(AudioPlaybackState) _then) = _$AudioPlaybackStateCopyWithImpl;
@useResult
$Res call({
 Set<String> activeSoundIds, bool isSoloMode
});




}
/// @nodoc
class _$AudioPlaybackStateCopyWithImpl<$Res>
    implements $AudioPlaybackStateCopyWith<$Res> {
  _$AudioPlaybackStateCopyWithImpl(this._self, this._then);

  final AudioPlaybackState _self;
  final $Res Function(AudioPlaybackState) _then;

/// Create a copy of AudioPlaybackState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? activeSoundIds = null,Object? isSoloMode = null,}) {
  return _then(_self.copyWith(
activeSoundIds: null == activeSoundIds ? _self.activeSoundIds : activeSoundIds // ignore: cast_nullable_to_non_nullable
as Set<String>,isSoloMode: null == isSoloMode ? _self.isSoloMode : isSoloMode // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [AudioPlaybackState].
extension AudioPlaybackStatePatterns on AudioPlaybackState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AudioPlaybackState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AudioPlaybackState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AudioPlaybackState value)  $default,){
final _that = this;
switch (_that) {
case _AudioPlaybackState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AudioPlaybackState value)?  $default,){
final _that = this;
switch (_that) {
case _AudioPlaybackState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Set<String> activeSoundIds,  bool isSoloMode)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AudioPlaybackState() when $default != null:
return $default(_that.activeSoundIds,_that.isSoloMode);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Set<String> activeSoundIds,  bool isSoloMode)  $default,) {final _that = this;
switch (_that) {
case _AudioPlaybackState():
return $default(_that.activeSoundIds,_that.isSoloMode);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Set<String> activeSoundIds,  bool isSoloMode)?  $default,) {final _that = this;
switch (_that) {
case _AudioPlaybackState() when $default != null:
return $default(_that.activeSoundIds,_that.isSoloMode);case _:
  return null;

}
}

}

/// @nodoc


class _AudioPlaybackState with DiagnosticableTreeMixin implements AudioPlaybackState {
  const _AudioPlaybackState({final  Set<String> activeSoundIds = const {}, this.isSoloMode = false}): _activeSoundIds = activeSoundIds;
  

 final  Set<String> _activeSoundIds;
@override@JsonKey() Set<String> get activeSoundIds {
  if (_activeSoundIds is EqualUnmodifiableSetView) return _activeSoundIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_activeSoundIds);
}

@override@JsonKey() final  bool isSoloMode;

/// Create a copy of AudioPlaybackState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AudioPlaybackStateCopyWith<_AudioPlaybackState> get copyWith => __$AudioPlaybackStateCopyWithImpl<_AudioPlaybackState>(this, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'AudioPlaybackState'))
    ..add(DiagnosticsProperty('activeSoundIds', activeSoundIds))..add(DiagnosticsProperty('isSoloMode', isSoloMode));
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AudioPlaybackState&&const DeepCollectionEquality().equals(other._activeSoundIds, _activeSoundIds)&&(identical(other.isSoloMode, isSoloMode) || other.isSoloMode == isSoloMode));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_activeSoundIds),isSoloMode);

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'AudioPlaybackState(activeSoundIds: $activeSoundIds, isSoloMode: $isSoloMode)';
}


}

/// @nodoc
abstract mixin class _$AudioPlaybackStateCopyWith<$Res> implements $AudioPlaybackStateCopyWith<$Res> {
  factory _$AudioPlaybackStateCopyWith(_AudioPlaybackState value, $Res Function(_AudioPlaybackState) _then) = __$AudioPlaybackStateCopyWithImpl;
@override @useResult
$Res call({
 Set<String> activeSoundIds, bool isSoloMode
});




}
/// @nodoc
class __$AudioPlaybackStateCopyWithImpl<$Res>
    implements _$AudioPlaybackStateCopyWith<$Res> {
  __$AudioPlaybackStateCopyWithImpl(this._self, this._then);

  final _AudioPlaybackState _self;
  final $Res Function(_AudioPlaybackState) _then;

/// Create a copy of AudioPlaybackState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? activeSoundIds = null,Object? isSoloMode = null,}) {
  return _then(_AudioPlaybackState(
activeSoundIds: null == activeSoundIds ? _self._activeSoundIds : activeSoundIds // ignore: cast_nullable_to_non_nullable
as Set<String>,isSoloMode: null == isSoloMode ? _self.isSoloMode : isSoloMode // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
