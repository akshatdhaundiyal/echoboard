import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:echoboard/features/soundboard/domain/models/sound_item.dart';

part 'audio_playback_controller.g.dart';

class AudioPlaybackState {
  final Set<String> activeSoundIds;
  final bool isSoloMode;

  AudioPlaybackState({
    this.activeSoundIds = const {},
    this.isSoloMode = false,
  });

  AudioPlaybackState copyWith({
    Set<String>? activeSoundIds,
    bool? isSoloMode,
  }) {
    return AudioPlaybackState(
      activeSoundIds: activeSoundIds ?? this.activeSoundIds,
      isSoloMode: isSoloMode ?? this.isSoloMode,
    );
  }
}

@riverpod
class AudioPlaybackController extends _$AudioPlaybackController {
  // Map of soundId -> AudioPlayer instance
  final Map<String, AudioPlayer> _players = {};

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

  // Toggle Solo mode
  void setSoloMode(bool enabled) {
    state = state.copyWith(isSoloMode: enabled);
  }

  // Play a sound item
  Future<void> play(SoundItem item) async {
    final soundId = item.id;

    // If solo mode is enabled, stop all other sounds before playing
    if (state.isSoloMode) {
      await stopAll();
    }

    AudioPlayer? player = _players[soundId];

    // If the player doesn't exist, create it and register listeners
    if (player == null) {
      player = AudioPlayer();
      _players[soundId] = player;

      // Listen for when playback completes to update UI state
      player.onPlayerComplete.listen((event) {
        _removeActiveSound(soundId);
      });

      player.onLog.listen(
        (log) => debugPrint('AudioPlayer Log ($soundId): $log'),
        onError: (err) => debugPrint('AudioPlayer Error ($soundId): $err'),
      );
    }

    // Stop current playback if it's already playing, so it restarts cleanly
    if (state.activeSoundIds.contains(soundId)) {
      await player.stop();
      _removeActiveSound(soundId);
    }

    // Apply settings
    await player.setVolume(item.volume);
    await player.setReleaseMode(item.isLooping ? ReleaseMode.loop : ReleaseMode.release);
    await player.setPlaybackRate(item.playbackRate);

    // Mark as active
    _addActiveSound(soundId);

    try {
      // Start playback
      await player.play(DeviceFileSource(item.filePath));
    } catch (e) {
      debugPrint('Error playing sound $soundId: $e');
      _removeActiveSound(soundId);
    }
  }

  // Stop a specific sound
  Future<void> stop(String soundId) async {
    final player = _players[soundId];
    if (player != null) {
      await player.stop();
      _removeActiveSound(soundId);
    }
  }

  // Stop all playing sounds
  Future<void> stopAll() async {
    final playingIds = List<String>.from(state.activeSoundIds);
    for (final id in playingIds) {
      final player = _players[id];
      if (player != null) {
        await player.stop();
      }
    }
    state = state.copyWith(activeSoundIds: {});
  }

  // Update volume in real-time
  Future<void> updateVolume(String soundId, double volume) async {
    final player = _players[soundId];
    if (player != null) {
      await player.setVolume(volume);
    }
  }

  // Update looping mode in real-time
  Future<void> updateLooping(String soundId, bool isLooping) async {
    final player = _players[soundId];
    if (player != null) {
      await player.setReleaseMode(isLooping ? ReleaseMode.loop : ReleaseMode.release);
    }
  }

  // Update playback rate (speed) in real-time
  Future<void> updatePlaybackRate(String soundId, double rate) async {
    final player = _players[soundId];
    if (player != null) {
      await player.setPlaybackRate(rate);
    }
  }

  // Helper methods to update active playing sets
  void _addActiveSound(String id) {
    state = state.copyWith(
      activeSoundIds: Set<String>.from(state.activeSoundIds)..add(id),
    );
  }

  void _removeActiveSound(String id) {
    state = state.copyWith(
      activeSoundIds: Set<String>.from(state.activeSoundIds)..remove(id),
    );
  }
}
