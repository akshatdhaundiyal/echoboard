// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'myinstants_service.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(myInstantsService)
final myInstantsServiceProvider = MyInstantsServiceProvider._();

final class MyInstantsServiceProvider
    extends
        $FunctionalProvider<
          MyInstantsService,
          MyInstantsService,
          MyInstantsService
        >
    with $Provider<MyInstantsService> {
  MyInstantsServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'myInstantsServiceProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$myInstantsServiceHash();

  @$internal
  @override
  $ProviderElement<MyInstantsService> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  MyInstantsService create(Ref ref) {
    return myInstantsService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(MyInstantsService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<MyInstantsService>(value),
    );
  }
}

String _$myInstantsServiceHash() => r'7412e8228702b25bc361186660bfe2c5d7032280';
