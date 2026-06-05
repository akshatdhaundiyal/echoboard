import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:echoboard/features/soundboard/domain/models/sound_item.dart';
import 'package:echoboard/features/soundboard/data/repositories/storage_service.dart';

part 'soundboard_controller.g.dart';

class SoundboardState {
  final List<SoundItem> sounds;
  final Set<String> categories;
  final String selectedCategory;
  final String searchQuery;
  final bool isLoading;

  SoundboardState({
    this.sounds = const [],
    this.categories = const {'All'},
    this.selectedCategory = 'All',
    this.searchQuery = '',
    this.isLoading = false,
  });

  SoundboardState copyWith({
    List<SoundItem>? sounds,
    Set<String>? categories,
    String? selectedCategory,
    String? searchQuery,
    bool? isLoading,
  }) {
    return SoundboardState(
      sounds: sounds ?? this.sounds,
      categories: categories ?? this.categories,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      searchQuery: searchQuery ?? this.searchQuery,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

@riverpod
class SoundboardController extends _$SoundboardController {
  @override
  SoundboardState build() {
    loadSounds(isInitial: true);
    return SoundboardState(isLoading: false);
  }

  StorageService get _storageService => ref.read(storageServiceProvider);

  // Load all sounds from storage
  Future<void> loadSounds({bool isInitial = false}) async {
    if (!isInitial) {
      state = state.copyWith(isLoading: true);
    }
    try {
      final sounds = await _storageService.loadSounds();
      final cats = {'All'};
      for (final s in sounds) {
        cats.add(s.category);
      }
      
      // If selected category is no longer in the list, fallback to All
      final selectedCat = cats.contains(state.selectedCategory) 
          ? state.selectedCategory 
          : 'All';

      state = state.copyWith(
        sounds: sounds,
        categories: cats,
        selectedCategory: selectedCat,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false);
    }
  }

  // Set category filter
  void selectCategory(String category) {
    state = state.copyWith(selectedCategory: category);
  }

  // Set search query filter
  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  // Add a local sound file
  Future<void> addLocalSound({
    required String sourceFilePath,
    required String title,
    required String category,
    required int colorValue,
    required String emoji,
  }) async {
    state = state.copyWith(isLoading: true);
    try {
      await _storageService.addLocalSound(
        sourceFilePath: sourceFilePath,
        title: title,
        category: category,
        colorValue: colorValue,
        emoji: emoji,
      );
      await loadSounds();
    } catch (e) {
      state = state.copyWith(isLoading: false);
      rethrow;
    }
  }

  // Download a remote sound (MyInstants or direct URL)
  Future<void> downloadRemoteSound({
    required String downloadUrl,
    required String title,
    required String category,
    required int colorValue,
    required String emoji,
    String? originalSourceUrl,
  }) async {
    state = state.copyWith(isLoading: true);
    try {
      await _storageService.downloadRemoteSound(
        downloadUrl: downloadUrl,
        title: title,
        category: category,
        colorValue: colorValue,
        emoji: emoji,
        originalSourceUrl: originalSourceUrl,
      );
      await loadSounds();
    } catch (e) {
      state = state.copyWith(isLoading: false);
      rethrow;
    }
  }

  // Edit an existing sound
  Future<void> editSound(SoundItem updatedSound) async {
    final index = state.sounds.indexWhere((s) => s.id == updatedSound.id);
    if (index != -1) {
      final updatedList = List<SoundItem>.from(state.sounds);
      updatedList[index] = updatedSound;
      state = state.copyWith(sounds: updatedList);
      await _storageService.saveSounds(updatedList);
      await loadSounds(); // Reload categories
    }
  }

  // Delete a sound
  Future<void> deleteSound(SoundItem soundToDelete) async {
    await _storageService.deleteSound(soundToDelete);
    await loadSounds();
  }
}

// A computed provider that filters sounds reactively based on selection and query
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
