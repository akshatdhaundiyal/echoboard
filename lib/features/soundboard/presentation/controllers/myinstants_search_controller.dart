import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:echoboard/features/soundboard/data/repositories/myinstants_service.dart';
import 'package:echoboard/features/soundboard/presentation/controllers/soundboard_controller.dart';
import 'package:echoboard/core/theme/design_tokens.dart';

part 'myinstants_search_controller.g.dart';
part 'myinstants_search_controller.freezed.dart';

@freezed
abstract class MyInstantsSearchState with _$MyInstantsSearchState {
  const factory MyInstantsSearchState({
    @Default([]) List<MyInstantsSound> results,
    @Default(false) bool isSearching,
    String? currentlyPreviewingUrl,
    @Default({}) Map<String, bool> downloadingUrls, // mp3Url -> isDownloading
  }) = _MyInstantsSearchState;
}

@riverpod
class MyInstantsSearchController extends _$MyInstantsSearchController {
  final AudioPlayer _previewPlayer = AudioPlayer();

  @override
  MyInstantsSearchState build() {
    // Listen for complete state to clear preview highlight
    _previewPlayer.onPlayerComplete.listen((event) {
      state = state.copyWith(currentlyPreviewingUrl: null);
    });

    _previewPlayer.onLog.listen((log) => debugPrint('PreviewPlayer: $log'));

    ref.onDispose(() {
      _previewPlayer.dispose();
    });

    return const MyInstantsSearchState();
  }

  MyInstantsService get _myInstantsService => ref.read(myInstantsServiceProvider);

  // Perform MyInstants search
  Future<void> search(String query) async {
    if (query.trim().isEmpty) return;

    // Stop current preview
    await stopPreview();

    state = state.copyWith(
      isSearching: true,
      currentlyPreviewingUrl: null,
    );

    try {
      final results = await _myInstantsService.search(query);
      state = state.copyWith(
        results: results,
        isSearching: false,
      );
    } catch (e) {
      debugPrint('Search failed: $e');
      state = state.copyWith(
        results: [],
        isSearching: false,
      );
      rethrow;
    }
  }

  // Toggle audio preview of search item
  Future<void> togglePreview(String mp3Url) async {
    try {
      if (state.currentlyPreviewingUrl == mp3Url) {
        await stopPreview();
      } else {
        await _previewPlayer.stop();
        state = state.copyWith(currentlyPreviewingUrl: mp3Url);
        await _previewPlayer.play(UrlSource(mp3Url));
      }
    } catch (e) {
      debugPrint('Error playing preview: $e');
      await stopPreview();
      rethrow;
    }
  }

  // Stop preview
  Future<void> stopPreview() async {
    await _previewPlayer.stop();
    state = state.copyWith(currentlyPreviewingUrl: null);
  }

  // Download a searched sound item and add it to our local soundboard
  Future<void> downloadSound(MyInstantsSound sound) async {
    final updatedDownloads = Map<String, bool>.from(state.downloadingUrls);
    updatedDownloads[sound.mp3Url] = true;
    state = state.copyWith(downloadingUrls: updatedDownloads);

    try {
      final soundboard = ref.read(soundboardControllerProvider.notifier);
      
      final color = AppPresets.colors[sound.title.length % AppPresets.colors.length];
      final emoji = AppPresets.emojis[sound.title.hashCode % AppPresets.emojis.length];

      await soundboard.downloadRemoteSound(
        downloadUrl: sound.mp3Url,
        title: sound.title,
        category: 'MyInstants',
        colorValue: color,
        emoji: emoji,
        originalSourceUrl: sound.pageUrl,
      );
    } catch (e) {
      debugPrint('Error downloading sound from search: $e');
      rethrow;
    } finally {
      final cleanDownloads = Map<String, bool>.from(state.downloadingUrls);
      cleanDownloads.remove(sound.mp3Url);
      state = state.copyWith(downloadingUrls: cleanDownloads);
    }
  }
}
