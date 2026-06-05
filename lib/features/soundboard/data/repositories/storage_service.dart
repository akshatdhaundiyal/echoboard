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

  // Load all sounds from shared preferences (optionally sync with disk)
  Future<List<SoundItem>> loadSounds({bool syncWithDisk = false}) async {
    final loaded = await loadSoundsFromPrefs();
    if (syncWithDisk) {
      return _scanAndSyncLocalFiles(loaded);
    }
    return loaded;
  }

  // Load all sounds from shared preferences metadata only (fast, no directory scan)
  Future<List<SoundItem>> loadSoundsFromPrefs() async {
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
    return loaded;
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

    final currentSounds = await loadSoundsFromPrefs();
    currentSounds.add(newItem);
    await saveSounds(currentSounds);

    return newItem;
  }

  // Helper to check for private or loopback IP addresses/hosts to prevent SSRF
  bool _isPrivateOrLoopbackHost(String host) {
    if (host.isEmpty) return false;
    final lowerHost = host.toLowerCase();
    if (lowerHost == 'localhost') return true;
    if (lowerHost == '127.0.0.1' || lowerHost == '::1' || lowerHost == '0.0.0.0') return true;

    // Matches 127.x.x.x (loopback)
    if (RegExp(r'^127\.\d+\.\d+\.\d+$').hasMatch(host)) return true;
    // Matches 10.x.x.x (private)
    if (RegExp(r'^10\.\d+\.\d+\.\d+$').hasMatch(host)) return true;
    // Matches 192.168.x.x (private)
    if (RegExp(r'^192\.168\.\d+\.\d+$').hasMatch(host)) return true;
    // Matches 172.16.x.x to 172.31.x.x (private)
    if (RegExp(r'^172\.(1[6-9]|2\d|3[01])\.\d+\.\d+$').hasMatch(host)) return true;
    // Matches 169.254.x.x (link-local)
    if (RegExp(r'^169\.254\.\d+\.\d+$').hasMatch(host)) return true;
    // Matches IPv6 link-local fe80::/10 or unique local fc00::/7 addresses
    if (RegExp(r'^[fF][cCdD][0-9a-fA-F]{2}:').hasMatch(host)) return true;
    if (RegExp(r'^[fF][eE][89aAbB][0-9a-fA-F]:').hasMatch(host)) return true;

    return false;
  }

  void _validateUrl(String urlString) {
    final uri = Uri.tryParse(urlString);
    if (uri == null) {
      throw ArgumentError('Invalid URL format.');
    }
    if (uri.scheme != 'http' && uri.scheme != 'https') {
      throw ArgumentError('Only HTTP and HTTPS URL schemes are supported.');
    }
    if (uri.host.isEmpty) {
      throw ArgumentError('URL host cannot be empty.');
    }
    if (_isPrivateOrLoopbackHost(uri.host)) {
      throw ArgumentError('Downloads from local or private network addresses are restricted.');
    }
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
    _validateUrl(downloadUrl);
    if (originalSourceUrl != null) {
      _validateUrl(originalSourceUrl);
    }

    final storageDir = await _getStorageDirectory();
    final String uniqueId = _uuid.v4();
    // Default to .mp3 extension
    final String destFileName = '$uniqueId.mp3';
    final String destPath = '${storageDir.path}${Platform.pathSeparator}$destFileName';

    final client = http.Client();
    try {
      final request = http.Request('GET', Uri.parse(downloadUrl));
      request.headers['User-Agent'] = 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36';

      final streamedResponse = await client.send(request);

      if (streamedResponse.statusCode != 200) {
        throw Exception('Failed to download audio file (Status Code: ${streamedResponse.statusCode})');
      }

      // Validate Content-Type
      final contentType = streamedResponse.headers['content-type'] ?? '';
      if (contentType.isNotEmpty &&
          !contentType.startsWith('audio/') &&
          !contentType.startsWith('application/octet-stream')) {
        throw Exception('Invalid Content-Type: $contentType. Must be an audio file.');
      }

      // Validate Content-Length header if present
      final contentLength = streamedResponse.contentLength;
      const int maxLimit = 50 * 1024 * 1024; // 50MB
      if (contentLength != null && contentLength > maxLimit) {
        throw Exception('File size exceeds the 50MB limit.');
      }

      // Read bytes chunk-by-chunk and count to enforce the 50MB limit dynamically
      final List<int> bytes = [];
      int downloadedBytes = 0;

      await for (final chunk in streamedResponse.stream) {
        downloadedBytes += chunk.length;
        if (downloadedBytes > maxLimit) {
          throw Exception('File size limit of 50MB exceeded during transfer.');
        }
        bytes.addAll(chunk);
      }

      // Save file
      final File destFile = File(destPath);
      await destFile.writeAsBytes(bytes);
    } finally {
      client.close();
    }

    final newItem = SoundItem(
      id: uniqueId,
      title: title,
      filePath: destPath,
      sourceUrl: originalSourceUrl ?? downloadUrl,
      category: category,
      colorValue: colorValue,
      emoji: emoji,
    );

    final currentSounds = await loadSoundsFromPrefs();
    currentSounds.add(newItem);
    await saveSounds(currentSounds);

    return newItem;
  }

  // Delete a sound item and its associated physical file
  Future<void> deleteSound(SoundItem item) async {
    final currentSounds = await loadSoundsFromPrefs();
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
    final currentSounds = await loadSoundsFromPrefs();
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
