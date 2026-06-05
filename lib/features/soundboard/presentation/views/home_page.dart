import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:echoboard/features/soundboard/presentation/controllers/soundboard_controller.dart';
import 'package:echoboard/features/soundboard/presentation/controllers/audio_playback_controller.dart';
import 'package:echoboard/features/soundboard/presentation/widgets/sound_tile.dart';
import 'package:echoboard/features/soundboard/presentation/widgets/add_sound_dialog.dart';
import 'package:echoboard/features/soundboard/presentation/views/dj_mixer_page.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  int _selectedIndex = 0;

  // Open add sound dialog
  void _openAddSoundDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return const AddSoundDialog();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.of(context).size.width;
    final bool isWideScreen = width > 900;

    // View content based on selected index
    final Widget currentView = _selectedIndex == 0
        ? _buildSoundboardView(context)
        : const DJMixerPage();

    return Scaffold(
      backgroundColor: const Color(0xFF0C0A14), // Deep dark workspace
      body: Row(
        children: [
          // Left-side Navigation Rail on Desktop/Wide screens
          if (isWideScreen)
            NavigationRail(
              selectedIndex: _selectedIndex,
              onDestinationSelected: (index) {
                setState(() {
                  _selectedIndex = index;
                });
              },
              backgroundColor: const Color(0xFF13111C),
              labelType: NavigationRailLabelType.all,
              selectedIconTheme: const IconThemeData(color: Colors.purpleAccent),
              unselectedIconTheme: const IconThemeData(color: Colors.white30),
              selectedLabelTextStyle: const TextStyle(color: Colors.purpleAccent, fontWeight: FontWeight.bold, fontSize: 12),
              unselectedLabelTextStyle: const TextStyle(color: Colors.white30, fontSize: 12),
              destinations: const [
                NavigationRailDestination(
                  icon: Icon(Icons.grid_view_outlined),
                  selectedIcon: Icon(Icons.grid_view),
                  label: Text('Soundboard'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.album_outlined),
                  selectedIcon: Icon(Icons.album),
                  label: Text('DJ Mixer'),
                ),
              ],
            ),

          // Main View Content
          Expanded(
            child: currentView,
          ),
        ],
      ),
      bottomNavigationBar: !isWideScreen
          ? BottomNavigationBar(
              currentIndex: _selectedIndex,
              onTap: (index) {
                setState(() {
                  _selectedIndex = index;
                });
              },
              backgroundColor: const Color(0xFF13111C),
              selectedItemColor: Colors.purpleAccent,
              unselectedItemColor: Colors.white30,
              selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold),
              items: const [
                BottomNavigationBarItem(
                  icon: Icon(Icons.grid_view_outlined),
                  activeIcon: Icon(Icons.grid_view),
                  label: 'Soundboard',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.album_outlined),
                  activeIcon: Icon(Icons.album),
                  label: 'DJ Mixer',
                ),
              ],
            )
          : null,
      floatingActionButton: _selectedIndex == 0
          ? FloatingActionButton.extended(
              onPressed: _openAddSoundDialog,
              backgroundColor: Colors.purpleAccent,
              foregroundColor: Colors.white,
              elevation: 6,
              icon: const Icon(Icons.add),
              label: const Text('Add Sound', style: TextStyle(fontWeight: FontWeight.bold)),
            )
          : null,
    );
  }

  Widget _buildSoundboardView(BuildContext context) {
    // Watch soundboard state
    final boardState = ref.watch(soundboardControllerProvider);
    // Watch filtered sounds list
    final filteredSounds = ref.watch(filteredSoundsProvider);
    // Watch audio playing state
    final audioState = ref.watch(audioPlaybackControllerProvider);

    final isAnyPlaying = audioState.activeSoundIds.isNotEmpty;

    return Stack(
      children: [
        // --- AMBIENT GRADIENT BLOBS ---
        Positioned(
          top: -100,
          left: -100,
          child: Container(
            width: 350,
            height: 350,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFF8A2BE2).withValues(alpha: 0.18), // Violet glow
            ),
          ),
        ),
        Positioned(
          bottom: -50,
          right: -50,
          child: Container(
            width: 300,
            height: 300,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFFFF1493).withValues(alpha: 0.15), // Deep Pink glow
            ),
          ),
        ),

        // --- MAIN PAGE CONTENT ---
        SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. App Bar Header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
                child: Builder(
                  builder: (context) {
                    final double width = MediaQuery.of(context).size.width;
                    final bool isSmallScreen = width < 480;

                    return Row(
                      children: [
                        // Logo & Name
                        Icon(Icons.blur_on_outlined, color: Colors.purpleAccent, size: isSmallScreen ? 28 : 36),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'EchoBoard',
                                style: TextStyle(
                                  fontSize: isSmallScreen ? 18 : 22,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                  letterSpacing: 0.8,
                                ),
                              ),
                              if (!isSmallScreen)
                                Text(
                                  'Your Personal Soundboard',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.white.withValues(alpha: 0.4),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),

                        // Solo / Overlap toggle switch
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Overlap Toggle Icon Button
                            ExcludeSemantics(
                              child: Tooltip(
                                message: audioState.isSoloMode 
                                    ? 'Solo Play (One sound at a time)' 
                                    : 'Overlap Play (Multiple sounds at once)',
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
                                    color: !audioState.isSoloMode 
                                        ? Colors.purpleAccent 
                                        : Colors.white54
                                  ),
                                  side: BorderSide(
                                    color: !audioState.isSoloMode 
                                        ? Colors.purpleAccent.withValues(alpha: 0.5) 
                                        : Colors.white10
                                  ),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),

                            // Stop All Button
                            IconButton(
                              icon: const Icon(Icons.stop_circle),
                              iconSize: isSmallScreen ? 28 : 34,
                              constraints: const BoxConstraints(),
                              padding: const EdgeInsets.all(6),
                              color: isAnyPlaying ? Colors.redAccent : Colors.white24,
                              tooltip: 'Stop All Sounds',
                              onPressed: isAnyPlaying 
                                  ? () => ref.read(audioPlaybackControllerProvider.notifier).stopAll() 
                                  : null,
                            ),
                          ],
                        ),
                      ],
                    );
                  }
                ),
              ),

              // 2. Local Search Bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 4.0),
                child: TextField(
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                  onChanged: (val) {
                    ref.read(soundboardControllerProvider.notifier).setSearchQuery(val);
                  },
                  decoration: InputDecoration(
                    hintText: 'Filter sounds...',
                    hintStyle: const TextStyle(color: Colors.white30),
                    prefixIcon: const Icon(Icons.filter_list, color: Colors.white30, size: 20),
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

              // 3. Categories horizontal chips list
              if (boardState.categories.length > 1)
                Container(
                  height: 52,
                  margin: const EdgeInsets.only(top: 12),
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    children: boardState.categories.map((cat) {
                      final isSelected = cat == boardState.selectedCategory;
                      final count = cat == 'All' 
                          ? boardState.sounds.length 
                          : boardState.sounds.where((s) => s.category == cat).length;

                      return Container(
                        margin: const EdgeInsets.only(right: 8, bottom: 8, top: 4),
                        child: ChoiceChip(
                          label: Row(
                            children: [
                              Text(cat),
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: isSelected 
                                      ? Colors.white.withValues(alpha: 0.2) 
                                      : Colors.white.withValues(alpha: 0.08),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  '$count',
                                  style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
                                ),
                              ),
                            ],
                          ),
                          selected: isSelected,
                          onSelected: (val) {
                            if (val) {
                              ref.read(soundboardControllerProvider.notifier).selectCategory(cat);
                            }
                          },
                          backgroundColor: Colors.white.withValues(alpha: 0.04),
                          selectedColor: Colors.purpleAccent,
                          labelStyle: TextStyle(
                            color: isSelected ? Colors.white : Colors.white70,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          ),
                          side: BorderSide(
                            color: isSelected 
                                ? Colors.purpleAccent 
                                : Colors.white.withValues(alpha: 0.05),
                          ),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      );
                    }).toList(),
                  ),
                ),

              // 4. Main grid list
              Expanded(
                child: boardState.isLoading
                    ? const Center(child: CircularProgressIndicator(color: Colors.purpleAccent))
                    : boardState.sounds.isEmpty
                        ? _buildEmptyState()
                        : filteredSounds.isEmpty
                            ? _buildNoResultsState()
                            : GridView.builder(
                                padding: const EdgeInsets.all(20),
                                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                                  maxCrossAxisExtent: 140,
                                  mainAxisSpacing: 16,
                                  crossAxisSpacing: 16,
                                  childAspectRatio: 1.0,
                                ),
                                itemCount: filteredSounds.length,
                                itemBuilder: (context, index) {
                                  final sound = filteredSounds[index];
                                  return SoundTile(
                                    key: ValueKey(sound.id),
                                    sound: sound,
                                  );
                                },
                              ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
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
              Icons.music_note_outlined,
              size: 72,
              color: Colors.white24,
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Your Board is Empty!',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 48.0),
            child: Text(
              'Import some audio clips by searching myinstants.com, pasting URLs, or picking local MP3 files!',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white38,
                fontSize: 13,
              ),
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _openAddSoundDialog,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.purpleAccent.withValues(alpha: 0.15),
              foregroundColor: Colors.purpleAccent,
              side: const BorderSide(color: Colors.purpleAccent, width: 1.2),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            icon: const Icon(Icons.add),
            label: const Text('Add First Sound', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildNoResultsState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.search_off, size: 56, color: Colors.white24),
          const SizedBox(height: 12),
          const Text(
            'No matching sounds found',
            style: TextStyle(color: Colors.white70, fontSize: 16),
          ),
          const SizedBox(height: 4),
          const Text(
            'Try clearing your search query or select another category.',
            style: TextStyle(color: Colors.white38, fontSize: 12),
          ),
          const SizedBox(height: 16),
          TextButton(
            onPressed: () {
              ref.read(soundboardControllerProvider.notifier).setSearchQuery('');
              ref.read(soundboardControllerProvider.notifier).selectCategory('All');
            },
            child: const Text('Reset Filters', style: TextStyle(color: Colors.purpleAccent)),
          ),
        ],
      ),
    );
  }
}
