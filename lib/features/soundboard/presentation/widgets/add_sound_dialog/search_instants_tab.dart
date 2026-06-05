import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:echoboard/features/soundboard/data/repositories/myinstants_service.dart';
import 'package:echoboard/features/soundboard/presentation/controllers/myinstants_search_controller.dart';
import 'package:echoboard/core/widgets/glass_card.dart';

class SearchInstantsTab extends ConsumerStatefulWidget {
  const SearchInstantsTab({super.key});

  @override
  ConsumerState<SearchInstantsTab> createState() => _SearchInstantsTabState();
}

class _SearchInstantsTabState extends ConsumerState<SearchInstantsTab> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _performSearch() async {
    final query = _searchController.text.trim();
    if (query.isEmpty) return;

    try {
      await ref.read(myInstantsSearchControllerProvider.notifier).search(query);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to search MyInstants.com')),
        );
      }
    }
  }

  Future<void> _togglePreview(String mp3Url) async {
    try {
      await ref.read(myInstantsSearchControllerProvider.notifier).togglePreview(mp3Url);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not play sound preview')),
        );
      }
    }
  }

  Future<void> _downloadSearchItem(MyInstantsSound sound) async {
    try {
      await ref.read(myInstantsSearchControllerProvider.notifier).downloadSound(sound);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Downloaded "${sound.title}" successfully!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error downloading sound: $e'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final searchState = ref.watch(myInstantsSearchControllerProvider);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchController,
                  style: const TextStyle(color: Colors.white),
                  onSubmitted: (_) => _performSearch(),
                  decoration: const InputDecoration(
                    hintText: 'Search myinstants.com...',
                    hintStyle: TextStyle(color: Colors.white30),
                    prefixIcon: Icon(Icons.search, color: Colors.white54),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: searchState.isSearching ? null : _performSearch,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.purpleAccent,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                ),
                child: searchState.isSearching
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                      )
                    : const Text('Search'),
              ),
            ],
          ),
        ),
        Expanded(
          child: searchState.isSearching
              ? const Center(child: CircularProgressIndicator(color: Colors.purpleAccent))
              : searchState.results.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.search_off, size: 64, color: Colors.white24),
                          const SizedBox(height: 12),
                          const Text(
                            'No search results yet.\nType a keyword like "fart" or "anime" to begin!',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.white30),
                          ),
                        ],
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      itemCount: searchState.results.length,
                      separatorBuilder: (context, index) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final sound = searchState.results[index];
                        final isPreviewing = searchState.currentlyPreviewingUrl == sound.mp3Url;
                        final isDownloading = searchState.downloadingUrls[sound.mp3Url] ?? false;

                        return GlassCard(
                          opacity: isPreviewing ? 0.15 : 0.04,
                          color: isPreviewing ? Colors.purpleAccent : Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          child: ListTile(
                            leading: GestureDetector(
                              onTap: () => _togglePreview(sound.mp3Url),
                              child: CircleAvatar(
                                backgroundColor: isPreviewing 
                                    ? Colors.purpleAccent 
                                    : Colors.white.withValues(alpha: 0.08),
                                foregroundColor: Colors.white,
                                child: Icon(
                                  isPreviewing ? Icons.stop : Icons.play_arrow,
                                  size: 24,
                                ),
                              ),
                            ),
                            title: Text(
                              sound.title,
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                            ),
                            subtitle: const Text(
                              'myinstants.com',
                              style: TextStyle(color: Colors.white30, fontSize: 11),
                            ),
                            trailing: isDownloading
                                ? const SizedBox(
                                    width: 24,
                                    height: 24,
                                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.purpleAccent),
                                  )
                                : IconButton(
                                    icon: const Icon(Icons.download, color: Colors.purpleAccent),
                                    onPressed: () => _downloadSearchItem(sound),
                                  ),
                          ),
                        );
                      },
                    ),
        ),
      ],
    );
  }
}
