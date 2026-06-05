import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:echoboard/features/soundboard/presentation/controllers/soundboard_controller.dart';
import 'package:echoboard/features/soundboard/presentation/controllers/audio_playback_controller.dart';
import 'package:echoboard/core/widgets/glass_card.dart';
import 'package:echoboard/features/soundboard/presentation/widgets/mixer_channel_card.dart';
import 'package:echoboard/features/soundboard/presentation/widgets/visual_metronome.dart';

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

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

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

            final bottomInset = MediaQuery.of(context).viewInsets.bottom;
            return Padding(
              padding: EdgeInsets.only(bottom: bottomInset),
              child: Container(
                height: (MediaQuery.of(context).size.height * 0.7 - bottomInset).clamp(300.0, MediaQuery.of(context).size.height * 0.7),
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
                                  onTap: () async {
                                    try {
                                      await ref.read(audioPlaybackControllerProvider.notifier).play(sound);
                                      if (context.mounted) {
                                        Navigator.pop(context);
                                      }
                                    } catch (e) {
                                      if (context.mounted) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(
                                            content: Text('Failed to play/cue sound: ${sound.title}'),
                                            backgroundColor: Colors.redAccent,
                                          ),
                                        );
                                      }
                                    }
                                  },
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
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
      ),
    );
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
