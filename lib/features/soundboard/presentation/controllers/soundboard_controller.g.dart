// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'soundboard_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(SoundboardController)
final soundboardControllerProvider = SoundboardControllerProvider._();

final class SoundboardControllerProvider
    extends $NotifierProvider<SoundboardController, SoundboardState> {
  SoundboardControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'soundboardControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$soundboardControllerHash();

  @$internal
  @override
  SoundboardController create() => SoundboardController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SoundboardState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SoundboardState>(value),
    );
  }
}

String _$soundboardControllerHash() =>
    r'053d177d1a05e808df6460751335707d39cc321f';

abstract class _$SoundboardController extends $Notifier<SoundboardState> {
  SoundboardState build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<SoundboardState, SoundboardState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<SoundboardState, SoundboardState>,
              SoundboardState,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}

@ProviderFor(filteredSounds)
final filteredSoundsProvider = FilteredSoundsProvider._();

final class FilteredSoundsProvider
    extends
        $FunctionalProvider<List<SoundItem>, List<SoundItem>, List<SoundItem>>
    with $Provider<List<SoundItem>> {
  FilteredSoundsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'filteredSoundsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$filteredSoundsHash();

  @$internal
  @override
  $ProviderElement<List<SoundItem>> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  List<SoundItem> create(Ref ref) {
    return filteredSounds(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<SoundItem> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<SoundItem>>(value),
    );
  }
}

String _$filteredSoundsHash() => r'bbe09317a436ebb1e230ef1a623443bcce44af46';
