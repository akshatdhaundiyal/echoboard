// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'myinstants_search_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(MyInstantsSearchController)
final myInstantsSearchControllerProvider =
    MyInstantsSearchControllerProvider._();

final class MyInstantsSearchControllerProvider
    extends
        $NotifierProvider<MyInstantsSearchController, MyInstantsSearchState> {
  MyInstantsSearchControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'myInstantsSearchControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$myInstantsSearchControllerHash();

  @$internal
  @override
  MyInstantsSearchController create() => MyInstantsSearchController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(MyInstantsSearchState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<MyInstantsSearchState>(value),
    );
  }
}

String _$myInstantsSearchControllerHash() =>
    r'ffccac3220131052cc4af6a53104f4c4b9bbc54f';

abstract class _$MyInstantsSearchController
    extends $Notifier<MyInstantsSearchState> {
  MyInstantsSearchState build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<MyInstantsSearchState, MyInstantsSearchState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<MyInstantsSearchState, MyInstantsSearchState>,
              MyInstantsSearchState,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}
