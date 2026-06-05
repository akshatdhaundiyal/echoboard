import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:echoboard/features/soundboard/domain/models/sound_item.dart';
import 'package:echoboard/features/soundboard/presentation/controllers/soundboard_controller.dart';
import 'package:echoboard/features/soundboard/presentation/controllers/audio_playback_controller.dart';
import 'package:echoboard/core/widgets/glass_card.dart';

class DJMixerPage extends ConsumerStatefulWidget {
  const DJMixerPage({super.key});

  @override
  ConsumerState<DJMixerPage> createState() => _DJMixerPageState();
}

class _DJMixerPageState extends ConsumerState<DJMixerPage> {
  double _bpm = 120.0;
  double _masterVolume = 1.0;
  final List<DateTime> _tapTimes = [];
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  // Calculate BPM based on Tap Tempo button taps
  void _onTapTempo() {
    final now = DateTime.now();
    _tapTimes.add(now);

    // Keep only the last 5 taps
    if (_tapTimes.length > 5) {
      _tapTimes.removeAt(0);
    }

    if (_tapTimes.length > 1) {
      double totalMs = 0;
      for (int i = 0; i < _tapTimes.length - 1; i++) {
        totalMs += _tapTimes[i + 1].difference(_tapTimes[i]).inMilliseconds;
      }
      final avgMs = totalMs / (_tapTimes.length - 1);
      if (avgMs > 0) {
        final calculatedBpm = 60000.0 / avgMs;
        if (calculatedBpm >= 60 && calculatedBpm <= 180) {
          setState(() {
            _bpm = calculatedBpm.roundToDouble();
          });
        }
      }
    }
  }

  // Open bottom sheet to choose and play/cue a sound directly
  void _showCueSoundDialog() {
    setState(() {
      _searchQuery = '';
      _searchController.clear();
    });

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final allSounds = ref.watch(soundboardControllerProvider).sounds;
            final filtered = allSounds.where((sound) {
              return sound.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
                  sound.category.toLowerCase().contains(_searchQuery.toLowerCase());
            }).toList();

            return Container(
              height: MediaQuery.of(context).size.height * 0.7,
              decoration: const BoxDecoration(
                color: Color(0xFF13111C),
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              ),
              child: Column(
                children: [
                  // Drag handle
                  Center(
                    child: Container(
                      width: 48,
                      height: 5,
                      margin: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: Colors.white24,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Cue Sound to Deck',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close, color: Colors.white54),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                  ),
                  // Search field
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
                    child: TextField(
                      controller: _searchController,
                      style: const TextStyle(color: Colors.white, fontSize: 14),
                      onChanged: (val) {
                        setModalState(() {
                          _searchQuery = val;
                        });
                      },
                      decoration: InputDecoration(
                        hintText: 'Search sound to cue...',
                        hintStyle: const TextStyle(color: Colors.white30),
                        prefixIcon: const Icon(Icons.search, color: Colors.white30, size: 20),
                        filled: true,
                        fillColor: Colors.white.withValues(alpha: 0.03),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.06)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(color: Colors.purpleAccent, width: 1.0),
                        ),
                        contentPadding: const EdgeInsets.symmetric(vertical: 0),
                      ),
                    ),
                  ),
                  Expanded(
                    child: filtered.isEmpty
                        ? const Center(
                            child: Text(
                              'No sounds found',
                              style: TextStyle(color: Colors.white30),
                            ),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.all(20),
                            itemCount: filtered.length,
                            separatorBuilder: (context, index) => const SizedBox(height: 10),
                            itemBuilder: (context, index) {
                              final sound = filtered[index];
                              final color = Color(sound.colorValue);

                              return GlassCard(
                                opacity: 0.04,
                                color: color,
                                borderRadius: BorderRadius.circular(16),
                                child: ListTile(
                                  leading: CircleAvatar(
                                    backgroundColor: color.withValues(alpha: 0.1),
                                    child: Text(sound.emoji),
                                  ),
                                  title: Text(
                                    sound.title,
                                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                                  ),
                                  subtitle: Text(
                                    sound.category,
                                    style: const TextStyle(color: Colors.white30, fontSize: 11),
                                  ),
                                  trailing: Icon(Icons.add_circle_outline, color: color),
                                  onTap: () {
                                    // Play/cue sound
                                    ref.read(audioPlaybackControllerProvider.notifier).play(sound);
                                    Navigator.pop(context);
                                  },
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final audioState = ref.watch(audioPlaybackControllerProvider);
    final allSounds = ref.watch(soundboardControllerProvider).sounds;

    // Filter soundItems that are currently playing
    final activeSounds = allSounds.where((sound) => audioState.activeSoundIds.contains(sound.id)).toList();

    return ExcludeSemantics(
      child: Scaffold(
      backgroundColor: const Color(0xFF0C0A14), // Dark DJ workspace
      body: Stack(
        children: [
          // Gradient Background glow
          Positioned(
            top: -100,
            right: -100,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF8A2BE2).withValues(alpha: 0.12),
              ),
            ),
          ),
          Positioned(
            bottom: -80,
            left: -80,
            child: Container(
              width: 350,
              height: 350,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF00FFFF).withValues(alpha: 0.08),
              ),
            ),
          ),

          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 1. Title Bar
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
                  child: Builder(
                    builder: (context) {
                      final double width = MediaQuery.of(context).size.width;
                      final bool isSmallScreen = width < 480;

                      return Row(
                        children: [
                          Icon(Icons.album_outlined, color: Colors.purpleAccent, size: isSmallScreen ? 28 : 36),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'DJ MIXER DECK',
                                  style: TextStyle(
                                    fontSize: isSmallScreen ? 18 : 22,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                    letterSpacing: 1.2,
                                  ),
                                ),
                                Text(
                                  'Mix & Loop Channels',
                                  style: TextStyle(
                                    fontSize: isSmallScreen ? 10 : 12,
                                    color: Colors.white.withValues(alpha: 0.4),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          isSmallScreen
                              ? IconButton(
                                  onPressed: _showCueSoundDialog,
                                  icon: const Icon(Icons.music_video_outlined, color: Colors.purpleAccent),
                                  style: IconButton.styleFrom(
                                    backgroundColor: Colors.purpleAccent.withValues(alpha: 0.15),
                                    side: const BorderSide(color: Colors.purpleAccent, width: 1.2),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                    padding: const EdgeInsets.all(10),
                                  ),
                                )
                              : ElevatedButton.icon(
                                  onPressed: _showCueSoundDialog,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.purpleAccent.withValues(alpha: 0.15),
                                    foregroundColor: Colors.purpleAccent,
                                    side: const BorderSide(color: Colors.purpleAccent, width: 1.2),
                                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  ),
                                  icon: const Icon(Icons.music_video_outlined, size: 18),
                                  label: const Text('Cue Sound', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                                ),
                        ],
                      );
                    }
                  ),
                ),

                // 2. Global DJ Controller Card (BPM & Metronome)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
                  child: GlassCard(
                    opacity: 0.04,
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        children: [
                          Builder(
                            builder: (context) {
                              final double width = MediaQuery.of(context).size.width;
                              final bool isSmallScreen = width < 480;

                              return Wrap(
                                spacing: 12,
                                runSpacing: 8,
                                alignment: WrapAlignment.spaceBetween,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      VisualMetronome(bpm: _bpm),
                                      const SizedBox(width: 12),
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            '${_bpm.toInt()} BPM',
                                            style: TextStyle(
                                              fontSize: isSmallScreen ? 14 : 16,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.white,
                                            ),
                                          ),
                                          const Text(
                                            'Sync Rhythm',
                                            style: TextStyle(color: Colors.white30, fontSize: 10),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      // Solo Toggle
                                      Tooltip(
                                        message: audioState.isSoloMode ? 'Solo Mode Active' : 'Overlap Mode Active',
                                        child: ChoiceChip(
                                          visualDensity: isSmallScreen ? VisualDensity.compact : null,
                                          label: Text(
                                            audioState.isSoloMode ? 'SOLO' : 'OVERLAP',
                                            style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
                                          ),
                                          selected: !audioState.isSoloMode,
                                          onSelected: (val) {
                                            ref.read(audioPlaybackControllerProvider.notifier).setSoloMode(!val);
                                          },
                                          backgroundColor: Colors.white.withValues(alpha: 0.04),
                                          selectedColor: Colors.purpleAccent.withValues(alpha: 0.2),
                                          labelStyle: TextStyle(
                                            color: !audioState.isSoloMode ? Colors.purpleAccent : Colors.white54,
                                          ),
                                          side: BorderSide(
                                            color: !audioState.isSoloMode
                                                ? Colors.purpleAccent.withValues(alpha: 0.5)
                                                : Colors.white10,
                                          ),
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      // Tap Tempo
                                      ElevatedButton(
                                        onPressed: _onTapTempo,
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.white.withValues(alpha: 0.06),
                                          foregroundColor: Colors.white,
                                          elevation: 0,
                                          visualDensity: isSmallScreen ? VisualDensity.compact : null,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(8),
                                            side: const BorderSide(color: Colors.white10),
                                          ),
                                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                        ),
                                        child: const Text('TAP', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                                      ),
                                    ],
                                  ),
                                ],
                              );
                            }
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              const Icon(Icons.speed, color: Colors.white30, size: 18),
                              Expanded(
                                child: Slider(
                                  value: _bpm,
                                  min: 60.0,
                                  max: 180.0,
                                  activeColor: Colors.purpleAccent,
                                  inactiveColor: Colors.white10,
                                  onChanged: (val) {
                                    setState(() {
                                      _bpm = val.roundToDouble();
                                    });
                                  },
                                ),
                              ),
                              const SizedBox(width: 8),
                            ],
                          ),
                          const Divider(color: Colors.white10, height: 20),
                          // Master Volume Slider
                          Row(
                            children: [
                              const Icon(Icons.volume_up_outlined, color: Colors.white30, size: 20),
                              const SizedBox(width: 8),
                              const Text('Master Vol', style: TextStyle(color: Colors.white54, fontSize: 13)),
                              Expanded(
                                child: Slider(
                                  value: _masterVolume,
                                  min: 0.0,
                                  max: 1.0,
                                  activeColor: Colors.tealAccent,
                                  inactiveColor: Colors.white10,
                                  onChanged: (val) {
                                    setState(() {
                                      _masterVolume = val;
                                    });
                                    // Scale volumes of all active players dynamically
                                    for (final sound in activeSounds) {
                                      ref.read(audioPlaybackControllerProvider.notifier).updateVolume(
                                            sound.id,
                                            sound.volume * _masterVolume,
                                          );
                                    }
                                  },
                                ),
                              ),
                              Text(
                                '${(_masterVolume * 100).toInt()}%',
                                style: const TextStyle(color: Colors.white30, fontSize: 11),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // 3. Active Mixer Channels Deck
                Expanded(
                  child: activeSounds.isEmpty
                      ? _buildEmptyMixerState()
                      : ListView.separated(
                          padding: const EdgeInsets.all(20),
                          itemCount: activeSounds.length,
                          separatorBuilder: (context, index) => const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final sound = activeSounds[index];
                            final color = Color(sound.colorValue);

                            return MixerChannelCard(
                              sound: sound,
                              color: color,
                              masterVolume: _masterVolume,
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
    ));
  }

  Widget _buildEmptyMixerState() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.02),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.graphic_eq_outlined,
                size: 64,
                color: Colors.white24,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Mixer Console Empty',
              style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 48.0),
              child: Text(
                'No active channels. Click "Cue Sound" above or play sound tiles from the board to start mixing!',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white38, fontSize: 12),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _showCueSoundDialog,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.purpleAccent,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              icon: const Icon(Icons.add),
              label: const Text('Cue First Sound', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }
}

// Stateful card for each active mixer channel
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

// LED Pulsing Metronome Widget
class VisualMetronome extends StatefulWidget {
  final double bpm;
  const VisualMetronome({super.key, required this.bpm});

  @override
  State<VisualMetronome> createState() => _VisualMetronomeState();
}

class _VisualMetronomeState extends State<VisualMetronome> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _initController();
  }

  void _initController() {
    final durationMs = (60.0 / widget.bpm * 1000).toInt();
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: durationMs),
    )..repeat(reverse: true);
  }

  @override
  void didUpdateWidget(VisualMetronome oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.bpm != widget.bpm) {
      _controller.dispose();
      _initController();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Container(
            width: 18,
            height: 18,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Color.lerp(
                Colors.purpleAccent.withValues(alpha: 0.1),
                Colors.purpleAccent,
                _controller.value,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.purpleAccent.withValues(alpha: 0.6 * _controller.value),
                  blurRadius: 12 * _controller.value,
                  spreadRadius: 2 * _controller.value,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// Bouncing Equalizer visualizer
class BouncingEqualizer extends StatefulWidget {
  final Color color;
  const BouncingEqualizer({super.key, required this.color});

  @override
  State<BouncingEqualizer> createState() => _BouncingEqualizerState();
}

class _BouncingEqualizerState extends State<BouncingEqualizer> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: List.generate(4, (index) {
              final double factor = (sin(_controller.value * 2 * pi + (index * pi / 2.5)) + 1.0) / 2.0;
              final double height = 3.0 + (factor * 16.0);
              return Container(
                width: 3,
                height: height,
                margin: const EdgeInsets.symmetric(horizontal: 1.5),
                decoration: BoxDecoration(
                  color: widget.color,
                  borderRadius: BorderRadius.circular(1.5),
                ),
              );
            }),
          );
        },
      ),
    );
  }
}
