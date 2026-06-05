import 'dart:async';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:echoboard/features/soundboard/domain/models/sound_item.dart';
import 'package:echoboard/features/soundboard/data/repositories/storage_service.dart';

part 'soundboard_controller.g.dart';
part 'soundboard_controller.freezed.dart';

@freezed
abstract class SoundboardState with _$SoundboardState {
  const factory SoundboardState({
    @Default([]) List<SoundItem> sounds,
    @Default({'All'}) Set<String> categories,
    @Default('All') String selectedCategory,
    @Default('') String searchQuery,
    @Default(false) bool isLoading,
  }) = _SoundboardState;
}

@riverpod
class SoundboardController extends _$SoundboardController {
  Timer? _debounceTimer;

  @override
  SoundboardState build() {
    ref.onDispose(() {
      _debounceTimer?.cancel();
    });
    loadSounds(isInitial: true);
    return const SoundboardState();
  }

  StorageService get _storageService => ref.read(storageServiceProvider);

  // Load all sounds from storage
  Future<void> loadSounds({bool isInitial = false}) async {
    if (!isInitial) {
      state = state.copyWith(isLoading: true);
    }
    try {
      final sounds = await _storageService.loadSounds(syncWithDisk: isInitial);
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

  // Set search query filter with 300ms debounce
  void setSearchQuery(String query) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 300), () {
      state = state.copyWith(searchQuery: query);
    });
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
      final newItem = await _storageService.addLocalSound(
        sourceFilePath: sourceFilePath,
        title: title,
        category: category,
        colorValue: colorValue,
        emoji: emoji,
      );
      
      final updatedSounds = [...state.sounds, newItem];
      final updatedCats = Set<String>.from(state.categories)..add(category);
      state = state.copyWith(
        sounds: updatedSounds,
        categories: updatedCats,
        isLoading: false,
      );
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
      final newItem = await _storageService.downloadRemoteSound(
        downloadUrl: downloadUrl,
        title: title,
        category: category,
        colorValue: colorValue,
        emoji: emoji,
        originalSourceUrl: originalSourceUrl,
      );
      
      final updatedSounds = [...state.sounds, newItem];
      final updatedCats = Set<String>.from(state.categories)..add(category);
      state = state.copyWith(
        sounds: updatedSounds,
        categories: updatedCats,
        isLoading: false,
      );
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
      
      final cats = {'All'};
      for (final s in updatedList) {
        cats.add(s.category);
      }
      
      final selectedCat = cats.contains(state.selectedCategory) 
          ? state.selectedCategory 
          : 'All';

      state = state.copyWith(
        sounds: updatedList,
        categories: cats,
        selectedCategory: selectedCat,
      );
      await _storageService.saveSounds(updatedList);
    }
  }

  // Delete a sound
  Future<void> deleteSound(SoundItem soundToDelete) async {
    final updatedList = List<SoundItem>.from(state.sounds)..removeWhere((s) => s.id == soundToDelete.id);
    
    final cats = {'All'};
    for (final s in updatedList) {
      cats.add(s.category);
    }
    
    final selectedCat = cats.contains(state.selectedCategory) 
        ? state.selectedCategory 
        : 'All';

    state = state.copyWith(
      sounds: updatedList,
      categories: cats,
      selectedCategory: selectedCat,
    );
    await _storageService.deleteSound(soundToDelete);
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
