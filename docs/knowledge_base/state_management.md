# State Management with Riverpod Generator (v3)

EchoBoard uses **Riverpod 3.x** and its code-generation framework (`riverpod_generator`) to manage state, manage resources, and compute data filters.

---

## Code Generation Conventions

To create a Riverpod provider, code files must define annotations and part imports.

### 1. Functional Providers
Functional providers are ideal for exposing stateless resources, APIs, or repositories:

```dart
// myinstants_service.dart
import 'package:riverpod_annotation/riverpod_annotation.dart';
part 'myinstants_service.g.dart';

@riverpod
MyInstantsService myInstantsService(Ref ref) {
  return MyInstantsService();
}
```
*Generated Result*: Automatically generates a `myInstantsServiceProvider` global provider.

### 2. Notifier Classes
Class-based notifiers are used when the state changes dynamically over time (e.g. settings, playing states, list changes):

```dart
// audio_playback_controller.dart
import 'package:riverpod_annotation/riverpod_annotation.dart';
part 'audio_playback_controller.g.dart';

@riverpod
class AudioPlaybackController extends _$AudioPlaybackController {
  @override
  AudioPlaybackState build() {
    return AudioPlaybackState();
  }

  // Add state modification methods
  void setSoloMode(bool enabled) {
    state = state.copyWith(isSoloMode: enabled);
  }
}
```
*Generated Result*: Automatically generates `audioPlaybackControllerProvider`.

---

## Key Controllers & Providers

### 1. [SoundboardController](file:///d:/lab/projects/echoboard/lib/features/soundboard/presentation/controllers/soundboard_controller.dart)
- **State**: `SoundboardState` (list of sounds, active filters, loading flags).
- **Duties**: Invokes storage actions and reloads categories on new sound additions.
- **Computed Selection**: A functional provider, `filteredSoundsProvider`, depends on the `SoundboardController` state and automatically filters the displayed grid on query changes:

```dart
@riverpod
List<SoundItem> filteredSounds(Ref ref) {
  final soundState = ref.watch(soundboardControllerProvider);
  List<SoundItem> results = List.from(soundState.sounds);

  if (soundState.selectedCategory != 'All') {
    results = results.where((s) => s.category == soundState.selectedCategory).toList();
  }
  if (soundState.searchQuery.trim().isNotEmpty) {
    results = results.where((s) => 
      s.title.toLowerCase().contains(soundState.searchQuery.toLowerCase())
    ).toList();
  }
  return results;
}
```

### 2. [AudioPlaybackController](file:///d:/lab/projects/echoboard/lib/features/soundboard/presentation/controllers/audio_playback_controller.dart)
- **State**: `AudioPlaybackState` (playing sound IDs set, solo mode boolean).
- **Duties**: Maps sound IDs to running `AudioPlayer` instances. Implements a dispose hook (`ref.onDispose`) to clean up players when the notifier is destroyed, avoiding memory leaks:

```dart
  @override
  AudioPlaybackState build() {
    ref.onDispose(() {
      for (final player in _players.values) {
        player.dispose();
      }
      _players.clear();
    });
    return AudioPlaybackState();
  }
```

### 3. [MyInstantsSearchController](file:///d:/lab/projects/echoboard/lib/features/soundboard/presentation/controllers/myinstants_search_controller.dart)
- **State**: `MyInstantsSearchState` (search result items, loading states, downloading states).
- **Duties**: Scraping and preview operations. Disposes of the active preview player automatically.

---

## Code Generation Commands

Ensure that code generation is running during development so that the `.g.dart` files are updated automatically on file saves:

```powershell
# Run a one-time build
flutter pub run build_runner build

# Run build runner in watch mode (recommended for hot reload)
flutter pub run build_runner watch
```

---

## UI/Animation State & Lifecycle Caveats

### SingleTickerProviderStateMixin Ticker Reuse
When building stateful widgets that manage animations (such as the metronome or equalizers) using `SingleTickerProviderStateMixin`, the state mixin restricts ticker allocation to exactly **one ticker** per state object lifetime.
- **Problem**: Re-creating or re-initializing the `AnimationController` inside `didUpdateWidget` or other dynamic lifecycle methods triggers a runtime error stating that multiple tickers were created.
- **Solution**: Dynamically update properties of the active `AnimationController` (such as `_controller.duration`) and invoke `_controller.repeat(reverse: true)` to update the animation cycle without disposing and re-allocating the controller itself:

```dart
  @override
  void didUpdateWidget(VisualMetronome oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.bpm != widget.bpm) {
      final durationMs = (60.0 / widget.bpm * 1000).toInt();
      _controller.duration = Duration(milliseconds: durationMs);
      _controller.repeat(reverse: true);
    }
  }
```
If you absolutely require multiple concurrent animation controllers in the same state, mix in `TickerProviderStateMixin` instead of `SingleTickerProviderStateMixin`.

