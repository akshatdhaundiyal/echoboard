import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:echoboard/features/soundboard/data/repositories/myinstants_service.dart';
import 'package:echoboard/features/soundboard/presentation/controllers/soundboard_controller.dart';

part 'myinstants_search_controller.g.dart';

class MyInstantsSearchState {
  final List<MyInstantsSound> results;
  final bool isSearching;
  final String? currentlyPreviewingUrl;
  final Map<String, bool> downloadingUrls; // mp3Url -> isDownloading

  MyInstantsSearchState({
    this.results = const [],
    this.isSearching = false,
    this.currentlyPreviewingUrl,
    this.downloadingUrls = const {},
  });

  MyInstantsSearchState copyWith({
    List<MyInstantsSound>? results,
    bool? isSearching,
    String? currentlyPreviewingUrl,
    Map<String, bool>? downloadingUrls,
  }) {
    return MyInstantsSearchState(
      results: results ?? this.results,
      isSearching: isSearching ?? this.isSearching,
      currentlyPreviewingUrl: currentlyPreviewingUrl, // Nullable override
      downloadingUrls: downloadingUrls ?? this.downloadingUrls,
    );
  }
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

    return MyInstantsSearchState();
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
      
      // Calculate a color/emoji based on sound title length / hash
      final colorPreset = [
        0xFFE57373, 0xFFF06292, 0xFFBA68C8, 0xFF7986CB, 0xFF4FC3F7,
        0xFF4DB6AC, 0xFFAED581, 0xFFFFD54F, 0xFFFF8A65, 0xFF90A4AE
      ];
      final emojiPreset = ['🔊', '😂', '🔥', '🎉', '😱', '👀', '🤡', '🎮', '🎵', '💀', '💥', '🤖'];
      
      final color = colorPreset[sound.title.length % colorPreset.length];
      final emoji = emojiPreset[sound.title.hashCode % emojiPreset.length];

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
