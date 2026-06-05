import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:echoboard/features/soundboard/domain/models/sound_item.dart';
import 'package:echoboard/features/soundboard/presentation/controllers/audio_playback_controller.dart';
import 'package:echoboard/features/soundboard/presentation/controllers/soundboard_controller.dart';
import 'package:echoboard/core/widgets/glass_card.dart';
import 'package:echoboard/features/soundboard/presentation/widgets/bouncing_equalizer.dart';

class MixerChannelCard extends ConsumerStatefulWidget {
  final SoundItem sound;
  final Color color;
  final double masterVolume;

  const MixerChannelCard({
    super.key,
    required this.sound,
    required this.color,
    required this.masterVolume,
  });

  @override
  ConsumerState<MixerChannelCard> createState() => _MixerChannelCardState();
}

class _MixerChannelCardState extends ConsumerState<MixerChannelCard> {
  late double _volume;
  late double _playbackRate;

  @override
  void initState() {
    super.initState();
    _volume = widget.sound.volume;
    _playbackRate = widget.sound.playbackRate;
  }

  @override
  void didUpdateWidget(MixerChannelCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.sound.volume != widget.sound.volume) {
      setState(() {
        _volume = widget.sound.volume;
      });
    }
    if (oldWidget.sound.playbackRate != widget.sound.playbackRate) {
      setState(() {
        _playbackRate = widget.sound.playbackRate;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      opacity: 0.05,
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        decoration: BoxDecoration(
          border: Border(left: BorderSide(color: widget.color, width: 4.0)),
        ),
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Channel Header
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: widget.color.withValues(alpha: 0.15),
                  radius: 18,
                  child: Text(widget.sound.emoji, style: const TextStyle(fontSize: 16)),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.sound.title,
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        widget.sound.category,
                        style: const TextStyle(color: Colors.white38, fontSize: 10),
                      ),
                    ],
                  ),
                ),
                BouncingEqualizer(color: widget.color),
                const SizedBox(width: 12),
                // Loop button
                IconButton(
                  constraints: const BoxConstraints(),
                  padding: const EdgeInsets.all(6),
                  icon: Icon(
                    widget.sound.isLooping ? Icons.loop : Icons.arrow_forward,
                    color: widget.sound.isLooping ? Colors.greenAccent : Colors.white30,
                    size: 20,
                  ),
                  onPressed: () {
                    final updated = widget.sound.copyWith(isLooping: !widget.sound.isLooping);
                    ref.read(soundboardControllerProvider.notifier).editSound(updated);
                    ref.read(audioPlaybackControllerProvider.notifier).updateLooping(widget.sound.id, !widget.sound.isLooping);
                  },
                  tooltip: widget.sound.isLooping ? 'Looping Enabled' : 'Looping Disabled',
                ),
                const SizedBox(width: 4),
                // Stop Channel Button
                IconButton(
                  constraints: const BoxConstraints(),
                  padding: const EdgeInsets.all(6),
                  icon: const Icon(Icons.stop_circle_outlined, color: Colors.redAccent, size: 22),
                  onPressed: () {
                    ref.read(audioPlaybackControllerProvider.notifier).stop(widget.sound.id);
                  },
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Volume Controller Slider
            Row(
              children: [
                const Icon(Icons.volume_down, color: Colors.white30, size: 16),
                const SizedBox(width: 8),
                const Text('Vol', style: TextStyle(color: Colors.white54, fontSize: 11)),
                Expanded(
                  child: Slider(
                    value: _volume,
                    min: 0.0,
                    max: 1.0,
                    activeColor: widget.color,
                    inactiveColor: Colors.white10,
                    onChanged: (val) {
                      setState(() {
                        _volume = val;
                      });
                      // Instantly update volume in active player (scaled by master volume)
                      ref.read(audioPlaybackControllerProvider.notifier).updateVolume(widget.sound.id, val * widget.masterVolume);
                    },
                    onChangeEnd: (val) {
                      // Save back to SharedPreferences only when user releases the slider to avoid excessive writes
                      final updated = widget.sound.copyWith(volume: val);
                      ref.read(soundboardControllerProvider.notifier).editSound(updated);
                    },
                  ),
                ),
                Text(
                  '${(_volume * 100).toInt()}%',
                  style: const TextStyle(color: Colors.white30, fontSize: 11),
                ),
              ],
            ),

            // Speed Controller Slider
            Row(
              children: [
                const Icon(Icons.speed, color: Colors.white30, size: 16),
                const SizedBox(width: 8),
                const Text('Pitch', style: TextStyle(color: Colors.white54, fontSize: 11)),
                Expanded(
                  child: Slider(
                    value: _playbackRate,
                    min: 0.5,
                    max: 2.0,
                    activeColor: Colors.tealAccent,
                    inactiveColor: Colors.white10,
                    onChanged: (val) {
                      setState(() {
                        _playbackRate = val;
                      });
                      // Instantly update playback speed in active player
                      ref.read(audioPlaybackControllerProvider.notifier).updatePlaybackRate(widget.sound.id, val);
                    },
                    onChangeEnd: (val) {
                      // Save back to SharedPreferences only when user releases the slider
                      final updated = widget.sound.copyWith(playbackRate: val);
                      ref.read(soundboardControllerProvider.notifier).editSound(updated);
                    },
                  ),
                ),
                Text(
                  '${_playbackRate.toStringAsFixed(1)}x',
                  style: const TextStyle(color: Colors.white30, fontSize: 11),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
