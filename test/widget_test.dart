import 'dart:io';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:path_provider/path_provider.dart';
import 'package:echoboard/features/soundboard/data/repositories/storage_service.dart';
import 'package:echoboard/features/soundboard/domain/models/sound_item.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('StorageService Tests', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
        const MethodChannel('plugins.flutter.io/path_provider'),
        (MethodCall methodCall) async {
          if (methodCall.method == 'getApplicationDocumentsDirectory' ||
              methodCall.method == 'getExternalStorageDirectory') {
            return '.';
          }
          return null;
        },
      );
    });

    test('Loads empty list by default', () async {
      final service = StorageService();
      final sounds = await service.loadSounds();
      expect(sounds, isEmpty);
    });

    test('Saves and loads sounds correctly with relative paths', () async {
      final service = StorageService();
      
      // Get the documents directory that path_provider resolves to in tests
      final docDir = await getApplicationDocumentsDirectory();
      
      final item = SoundItem(
        id: 'test-id',
        title: 'Test Sound',
        filePath: 'some/absolute/path/file.mp3',
        category: 'Test',
        colorValue: 0xFFFFFFFF,
        emoji: '🔥',
        isLooping: true,
        volume: 0.8,
        playbackRate: 1.5,
      );

      await service.saveSounds([item]);

      // Check SharedPreferences raw stored content - should only contain the filename
      final prefs = await SharedPreferences.getInstance();
      final storedList = prefs.getStringList('soundboard_items');
      expect(storedList, isNotNull);
      expect(storedList!.length, 1);
      expect(storedList.first, contains('"filePath":"file.mp3"'));
      expect(storedList.first, contains('"playbackRate":1.5'));

      // Load sounds and check that the path is reconstructed using the current docDir path
      final loaded = await service.loadSounds();
      expect(loaded.length, 1);
      expect(loaded.first.id, 'test-id');
      expect(loaded.first.title, 'Test Sound');
      
      final expectedPath = '${docDir.path}${Platform.pathSeparator}EchoBoard${Platform.pathSeparator}file.mp3';
      expect(loaded.first.filePath, expectedPath);
      expect(loaded.first.category, 'Test');
      expect(loaded.first.colorValue, 0xFFFFFFFF);
      expect(loaded.first.emoji, '🔥');
      expect(loaded.first.isLooping, isTrue);
      expect(loaded.first.volume, 0.8);
      expect(loaded.first.playbackRate, 1.5);
    });

    test('Loads legacy sounds lacking playbackRate property', () async {
      final service = StorageService();
      final prefs = await SharedPreferences.getInstance();

      // Store a raw JSON item resembling older app version (no playbackRate)
      const legacyJson = '{"id":"legacy-id","title":"Legacy Sound","filePath":"legacy.mp3","category":"Meme","colorValue":4293238642,"emoji":"😂","isLooping":1,"volume":0.9}';
      await prefs.setStringList('soundboard_items', [legacyJson]);

      final loaded = await service.loadSounds();
      expect(loaded.length, 1);
      expect(loaded.first.id, 'legacy-id');
      expect(loaded.first.title, 'Legacy Sound');
      expect(loaded.first.playbackRate, 1.0); // Should fallback to 1.0
    });
  });
}
