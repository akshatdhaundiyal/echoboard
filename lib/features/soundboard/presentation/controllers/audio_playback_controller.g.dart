// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'audio_playback_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(AudioPlaybackController)
final audioPlaybackControllerProvider = AudioPlaybackControllerProvider._();

final class AudioPlaybackControllerProvider
    extends $NotifierProvider<AudioPlaybackController, AudioPlaybackState> {
  AudioPlaybackControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'audioPlaybackControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$audioPlaybackControllerHash();

  @$internal
  @override
  AudioPlaybackController create() => AudioPlaybackController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AudioPlaybackState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AudioPlaybackState>(value),
    );
  }
}

String _$audioPlaybackControllerHash() =>
    r'b1dd1a0b826545878c6527e5bf07ab576453165d';

abstract class _$AudioPlaybackController extends $Notifier<AudioPlaybackState> {
  AudioPlaybackState build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<AudioPlaybackState, AudioPlaybackState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AudioPlaybackState, AudioPlaybackState>,
              AudioPlaybackState,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}
