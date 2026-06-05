import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:echoboard/features/soundboard/domain/models/sound_item.dart';
import 'package:echoboard/features/soundboard/presentation/controllers/audio_playback_controller.dart';
import 'package:echoboard/features/soundboard/presentation/controllers/soundboard_controller.dart';
import 'package:echoboard/core/widgets/glass_card.dart';

class SoundTile extends ConsumerStatefulWidget {
  final SoundItem sound;

  const SoundTile({
    super.key,
    required this.sound,
  });

  @override
  ConsumerState<SoundTile> createState() => _SoundTileState();
}

class _SoundTileState extends ConsumerState<SoundTile> {
  double _scale = 1.0;
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final themeColor = Color(widget.sound.colorValue);
    
    // Watch active playing sounds reactively
    final activeIds = ref.watch(audioPlaybackControllerProvider).activeSoundIds;
    final bool isPlaying = activeIds.contains(widget.sound.id);

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _scale = 0.92),
        onTapUp: (_) => setState(() => _scale = 1.0),
        onTapCancel: () => setState(() => _scale = 1.0),
        onTap: () {
          ref.read(audioPlaybackControllerProvider.notifier).play(widget.sound);
        },
        onLongPress: () => _showEditBottomSheet(context),
        child: AnimatedScale(
          scale: _scale * (_isHovered ? 1.03 : 1.0),
          duration: const Duration(milliseconds: 100),
          curve: Curves.easeOut,
          child: GlassCard(
            opacity: isPlaying ? 0.25 : 0.08,
            color: isPlaying ? themeColor : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isPlaying 
                  ? themeColor.withValues(alpha: 0.8) 
                  : _isHovered 
                      ? themeColor.withValues(alpha: 0.4) 
                      : Colors.white.withValues(alpha: 0.08),
              width: isPlaying ? 2.0 : 1.2,
            ),
            shadow: isPlaying
                ? BoxShadow(
                    color: themeColor.withValues(alpha: 0.4),
                    blurRadius: 15,
                    spreadRadius: 2,
                  )
                : _isHovered
                    ? BoxShadow(
                        color: themeColor.withValues(alpha: 0.15),
                        blurRadius: 8,
                        spreadRadius: 0,
                      )
                    : null,
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Stack(
                children: [
                  // Active Playback Indicator (Subtle background pulse)
                  if (isPlaying)
                    Positioned.fill(
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: RadialGradient(
                            colors: [
                              themeColor.withValues(alpha: 0.15),
                              Colors.transparent,
                            ],
                          ),
                        ),
                      ),
                    ),

                  // Looping & Volume Icons
                  Positioned(
                    top: 0,
                    right: 0,
                    child: Row(
                      children: [
                        if (widget.sound.isLooping)
                          Icon(
                            Icons.repeat,
                            size: 14,
                            color: isPlaying ? themeColor : Colors.white.withValues(alpha: 0.5),
                          ),
                        if (widget.sound.volume < 1.0) ...[
                          const SizedBox(width: 4),
                          Icon(
                            widget.sound.volume == 0.0 
                                ? Icons.volume_mute 
                                : Icons.volume_down,
                            size: 14,
                            color: Colors.white.withValues(alpha: 0.5),
                          ),
                        ],
                      ],
                    ),
                  ),

                  // Tile Content
                  Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Emoji Icon
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: isPlaying 
                                ? themeColor.withValues(alpha: 0.2) 
                                : themeColor.withValues(alpha: 0.08),
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            widget.sound.emoji,
                            style: const TextStyle(fontSize: 24),
                          ),
                        ),
                        const SizedBox(height: 6),
                        
                        // Sound Title
                        Flexible(
                          child: Text(
                            widget.sound.title,
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: isPlaying ? Colors.white : Colors.white.withValues(alpha: 0.9),
                              shadows: [
                                Shadow(
                                  offset: const Offset(0, 1),
                                  blurRadius: 2,
                                  color: Colors.black.withValues(alpha: 0.5),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Show Bottom Sheet to Edit/Delete the Sound
  void _showEditBottomSheet(BuildContext context) {
    final titleController = TextEditingController(text: widget.sound.title);
    final emojiController = TextEditingController(text: widget.sound.emoji);
    final categoryController = TextEditingController(text: widget.sound.category);
    int selectedColorValue = widget.sound.colorValue;
    bool isLooping = widget.sound.isLooping;
    double volume = widget.sound.volume;

    final beautifulColors = [
      0xFFE57373, // Red
      0xFFF06292, // Pink
      0xFFBA68C8, // Purple
      0xFF7986CB, // Indigo
      0xFF4FC3F7, // Light Blue
      0xFF4DB6AC, // Teal
      0xFFAED581, // Light Green
      0xFFFFD54F, // Amber
      0xFFFF8A65, // Orange
      0xFF90A4AE, // Blue Grey
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          decoration: const BoxDecoration(
            color: Color(0xFF1E1B29),
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            boxShadow: [
              BoxShadow(
                color: Colors.black54,
                blurRadius: 20,
                spreadRadius: 5,
              ),
            ],
          ),
          padding: const EdgeInsets.all(24.0),
          child: StatefulBuilder(
            builder: (context, setModalState) {
              return Padding(
                padding: EdgeInsets.only(
                  bottom: MediaQuery.of(context).viewInsets.bottom,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Header handle
                    Center(
                      child: Container(
                        width: 40,
                        height: 5,
                        margin: const EdgeInsets.only(bottom: 20),
                        decoration: BoxDecoration(
                          color: Colors.white24,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Customize Sound',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                          onPressed: () {
                            Navigator.pop(context);
                            _confirmDelete(context);
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Inputs
                    TextField(
                      controller: titleController,
                      style: const TextStyle(color: Colors.white),
                      decoration: _getInputDecoration('Sound Name', Icons.title),
                    ),
                    const SizedBox(height: 12),

                    Row(
                      children: [
                        Expanded(
                          flex: 1,
                          child: TextField(
                            controller: emojiController,
                            style: const TextStyle(color: Colors.white),
                            maxLength: 2,
                            decoration: _getInputDecoration('Emoji', Icons.emoji_emotions_outlined).copyWith(
                              counterText: '',
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 2,
                          child: TextField(
                            controller: categoryController,
                            style: const TextStyle(color: Colors.white),
                            decoration: _getInputDecoration('Category', Icons.category_outlined),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Volume control
                    Row(
                      children: [
                        const Icon(Icons.volume_up, color: Colors.white54, size: 20),
                        const SizedBox(width: 8),
                        const Text('Volume', style: TextStyle(color: Colors.white70)),
                        Expanded(
                          child: Slider(
                            value: volume,
                            min: 0.0,
                            max: 1.0,
                            activeColor: Color(selectedColorValue),
                            inactiveColor: Colors.white12,
                            onChanged: (val) {
                              setModalState(() => volume = val);
                              ref.read(audioPlaybackControllerProvider.notifier).updateVolume(widget.sound.id, val);
                            },
                          ),
                        ),
                        Text(
                          '${(volume * 100).toInt()}%',
                          style: const TextStyle(color: Colors.white54, fontSize: 12),
                        ),
                      ],
                    ),

                    // Loop control
                    SwitchListTile(
                      value: isLooping,
                      title: const Text('Loop Playback', style: TextStyle(color: Colors.white, fontSize: 15)),
                      subtitle: const Text('Repeats sound continuously', style: TextStyle(color: Colors.white30, fontSize: 12)),
                      activeThumbColor: Color(selectedColorValue),
                      contentPadding: EdgeInsets.zero,
                      onChanged: (val) {
                        setModalState(() => isLooping = val);
                        ref.read(audioPlaybackControllerProvider.notifier).updateLooping(widget.sound.id, val);
                      },
                    ),

                    const SizedBox(height: 12),
                    const Text('Tile Color', style: TextStyle(color: Colors.white70, fontSize: 14)),
                    const SizedBox(height: 8),

                    // Colors Palette Grid
                    SizedBox(
                      height: 44,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: beautifulColors.length,
                        separatorBuilder: (context, index) => const SizedBox(width: 8),
                        itemBuilder: (context, index) {
                          final colVal = beautifulColors[index];
                          final isSelected = colVal == selectedColorValue;
                          return GestureDetector(
                            onTap: () {
                              setModalState(() => selectedColorValue = colVal);
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: Color(colVal),
                                shape: BoxShape.circle,
                                border: isSelected 
                                    ? Border.all(color: Colors.white, width: 2.5) 
                                    : null,
                                boxShadow: isSelected
                                    ? [
                                        BoxShadow(
                                          color: Color(colVal).withValues(alpha: 0.6),
                                          blurRadius: 8,
                                        )
                                      ]
                                    : null,
                              ),
                            ),
                          );
                        },
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Action buttons
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => Navigator.pop(context),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: Colors.white24),
                              foregroundColor: Colors.white70,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            child: const Text('Cancel'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              final updated = widget.sound.copyWith(
                                title: titleController.text.trim().isEmpty 
                                    ? widget.sound.title 
                                    : titleController.text.trim(),
                                emoji: emojiController.text.trim().isEmpty 
                                    ? widget.sound.emoji 
                                    : emojiController.text.trim(),
                                category: categoryController.text.trim().isEmpty 
                                    ? widget.sound.category 
                                    : categoryController.text.trim(),
                                colorValue: selectedColorValue,
                                isLooping: isLooping,
                                volume: volume,
                              );
                              ref.read(soundboardControllerProvider.notifier).editSound(updated);
                              Navigator.pop(context);
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Color(selectedColorValue),
                              foregroundColor: Colors.black87,
                              textStyle: const TextStyle(fontWeight: FontWeight.bold),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              elevation: 4,
                            ),
                            child: const Text('Save Changes'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E1B29),
        title: const Text('Delete Sound', style: TextStyle(color: Colors.white)),
        content: Text(
          'Are you sure you want to delete "${widget.sound.title}"? This will permanently delete the downloaded file.',
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: Colors.white54)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // Stop sound first and then delete
              ref.read(audioPlaybackControllerProvider.notifier).stop(widget.sound.id);
              ref.read(soundboardControllerProvider.notifier).deleteSound(widget.sound);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            child: const Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  InputDecoration _getInputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Colors.white54, fontSize: 13),
      prefixIcon: Icon(icon, color: Colors.white30, size: 20),
      filled: true,
      fillColor: Colors.white.withValues(alpha: 0.04),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.purpleAccent, width: 1.2),
      ),
      contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
    );
  }
}
