import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:flutter/foundation.dart';
import 'package:echoboard/features/soundboard/domain/models/sound_item.dart';

part 'storage_service.g.dart';

@riverpod
StorageService storageService(Ref ref) {
  return StorageService();
}

class StorageService {
  static const String _storageKey = 'soundboard_items';
  final _uuid = const Uuid();

  // Helper to resolve the dedicated app storage directory
  Future<Directory> _getStorageDirectory() async {
    Directory baseDir;
    if (Platform.isAndroid) {
      // On Android, use the external files directory so it is user-accessible
      final extDir = await getExternalStorageDirectory();
      baseDir = extDir ?? await getApplicationDocumentsDirectory();
    } else {
      // On iOS and Windows, use the documents directory (which is user-exposed on iOS via Info.plist)
      baseDir = await getApplicationDocumentsDirectory();
    }

    final Directory appDir = Directory('${baseDir.path}${Platform.pathSeparator}EchoBoard');
    if (!await appDir.exists()) {
      await appDir.create(recursive: true);
    }
    return appDir;
  }

  // Load all sounds from shared preferences and sync with files on disk
  Future<List<SoundItem>> loadSounds() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = prefs.getStringList(_storageKey) ?? [];

    final docDir = await getApplicationDocumentsDirectory();
    final storageDir = await _getStorageDirectory();
    final separator = Platform.pathSeparator;
    final loaded = <SoundItem>[];
    
    for (final item in jsonList) {
      try {
        final sound = SoundItem.fromJson(item);
        // Extract the filename dynamically from the stored path (supporting both Windows and Unix slashes)
        final filename = sound.filePath.split(RegExp(r'[/\\]')).last;
        final absolutePath = '${storageDir.path}$separator$filename';
        
        final File file = File(absolutePath);
        if (!await file.exists()) {
          // Backward compatibility check: if it exists in the legacy root Documents folder, automatically migrate it.
          final File legacyFile = File('${docDir.path}$separator$filename');
          if (await legacyFile.exists()) {
            await legacyFile.copy(absolutePath);
            await legacyFile.delete();
            debugPrint('Migrated legacy sound file to: $absolutePath');
          }
        }
        
        loaded.add(sound.copyWith(filePath: absolutePath));
      } catch (e) {
        // Skip corrupt or outdated entries and log the error
        debugPrint('Error parsing sound item from SharedPreferences: $e');
      }
    }

    // Scan the EchoBoard folder for manually placed files and sync them
    return _scanAndSyncLocalFiles(loaded);
  }

  // Scan the storage directory for any audio files that aren't registered in metadata, and register them.
  Future<List<SoundItem>> _scanAndSyncLocalFiles(List<SoundItem> registeredSounds) async {
    try {
      final storageDir = await _getStorageDirectory();
      // List all entities in the storage directory
      final List<FileSystemEntity> entities = await storageDir.list().toList();
      final List<File> files = entities.whereType<File>().toList();

      final Set<String> registeredFilenames = registeredSounds
          .map((s) => s.filePath.split(RegExp(r'[/\\]')).last.toLowerCase())
          .toSet();

      final List<SoundItem> newSounds = [];
      final allowedExtensions = {'.mp3', '.wav', '.m4a', '.mp4', '.ogg', '.aac', '.caf', '.flac'};
      bool changed = false;

      for (final file in files) {
        final String path = file.path;
        final String filename = path.split(RegExp(r'[/\\]')).last;
        final int lastDot = filename.lastIndexOf('.');
        if (lastDot == -1) continue;
        
        final String extension = filename.substring(lastDot).toLowerCase();
        if (allowedExtensions.contains(extension)) {
          final String filenameLower = filename.toLowerCase();
          if (!registeredFilenames.contains(filenameLower)) {
            // Found an unregistered file in the EchoBoard folder! Register it.
            final String rawTitle = filename.substring(0, lastDot);
            // Clean up name: replace hyphens, underscores, or %20 with spaces
            final String cleanTitle = rawTitle
                .replaceAll(RegExp(r'[-_]'), ' ')
                .replaceAll('%20', ' ');
            
            // Capitalize title
            final String capitalizedTitle = cleanTitle.split(' ').map((word) {
              if (word.isEmpty) return '';
              return '${word[0].toUpperCase()}${word.substring(1)}';
            }).join(' ');

            final String uniqueId = _uuid.v4();
            final newItem = SoundItem(
              id: uniqueId,
              title: capitalizedTitle.trim().isEmpty ? 'Imported Sound' : capitalizedTitle,
              filePath: path,
              category: 'Imported',
              colorValue: 0xFF90A4AE, // default Blue Grey color
              emoji: '📂',
            );
            newSounds.add(newItem);
            registeredFilenames.add(filenameLower);
            changed = true;
            debugPrint('Automatically registered manual file upload: $filename as "$capitalizedTitle"');
          }
        }
      }

      if (changed) {
        final updatedList = [...registeredSounds, ...newSounds];
        await saveSounds(updatedList);
        return updatedList;
      }
    } catch (e) {
      debugPrint('Error scanning storage directory: $e');
    }
    return registeredSounds;
  }


  // Save all sounds to shared preferences
  Future<void> saveSounds(List<SoundItem> sounds) async {
    final prefs = await SharedPreferences.getInstance();
    // Save only the filename as a relative path to keep the JSON storage machine-independent
    final jsonList = sounds.map((item) {
      final filename = item.filePath.split(RegExp(r'[/\\]')).last;
      return item.copyWith(filePath: filename).toJson();
    }).toList();
    await prefs.setStringList(_storageKey, jsonList);
  }


  // Copy a local MP3 file to the app's document directory to ensure it is persistent
  Future<SoundItem> addLocalSound({
    required String sourceFilePath,
    required String title,
    required String category,
    required int colorValue,
    required String emoji,
  }) async {
    final File sourceFile = File(sourceFilePath);
    if (!await sourceFile.exists()) {
      throw Exception('Source file does not exist');
    }

    final storageDir = await _getStorageDirectory();
    final String extension = sourceFilePath.split('.').last;
    final String uniqueId = _uuid.v4();
    final String destFileName = '$uniqueId.$extension';
    final String destPath = '${storageDir.path}${Platform.pathSeparator}$destFileName';

    // Copy file
    await sourceFile.copy(destPath);

    final newItem = SoundItem(
      id: uniqueId,
      title: title,
      filePath: destPath,
      category: category,
      colorValue: colorValue,
      emoji: emoji,
    );

    final currentSounds = await loadSounds();
    currentSounds.add(newItem);
    await saveSounds(currentSounds);

    return newItem;
  }

  // Download an MP3 from a URL and save it locally
  Future<SoundItem> downloadRemoteSound({
    required String downloadUrl,
    required String title,
    required String category,
    required int colorValue,
    required String emoji,
    String? originalSourceUrl,
  }) async {
    final storageDir = await _getStorageDirectory();
    final String uniqueId = _uuid.v4();
    // Default to .mp3 extension
    final String destFileName = '$uniqueId.mp3';
    final String destPath = '${storageDir.path}${Platform.pathSeparator}$destFileName';

    // Set User-Agent to mimic a browser request (crucial for MyInstants)
    final response = await http.get(
      Uri.parse(downloadUrl),
      headers: {
        'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36',
      },
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to download audio file (Status Code: ${response.statusCode})');
    }

    // Save file
    final File destFile = File(destPath);
    await destFile.writeAsBytes(response.bodyBytes);

    final newItem = SoundItem(
      id: uniqueId,
      title: title,
      filePath: destPath,
      sourceUrl: originalSourceUrl ?? downloadUrl,
      category: category,
      colorValue: colorValue,
      emoji: emoji,
    );

    final currentSounds = await loadSounds();
    currentSounds.add(newItem);
    await saveSounds(currentSounds);

    return newItem;
  }

  // Delete a sound item and its associated physical file
  Future<void> deleteSound(SoundItem item) async {
    final currentSounds = await loadSounds();
    currentSounds.removeWhere((s) => s.id == item.id);
    await saveSounds(currentSounds);

    // Delete the file from the disk
    final file = File(item.filePath);
    if (await file.exists()) {
      await file.delete();
    }
  }

  // Clear all sounds (e.g. for factory reset)
  Future<void> clearAll() async {
    final currentSounds = await loadSounds();
    for (var sound in currentSounds) {
      final file = File(sound.filePath);
      if (await file.exists()) {
        await file.delete();
      }
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_storageKey);
  }
}
