import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import 'package:echoboard/features/soundboard/data/repositories/myinstants_service.dart';
import 'package:echoboard/features/soundboard/presentation/controllers/soundboard_controller.dart';
import 'package:echoboard/features/soundboard/presentation/controllers/myinstants_search_controller.dart';
import 'package:echoboard/core/widgets/glass_card.dart';

class AddSoundDialog extends ConsumerStatefulWidget {
  const AddSoundDialog({super.key});

  @override
  ConsumerState<AddSoundDialog> createState() => _AddSoundDialogState();
}

class _AddSoundDialogState extends ConsumerState<AddSoundDialog> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // Search Tab State
  final _searchController = TextEditingController();

  // Link Tab State
  final _linkFormKey = GlobalKey<FormState>();
  final _urlController = TextEditingController();
  final _linkTitleController = TextEditingController();
  final _linkCategoryController = TextEditingController(text: 'Downloads');
  final _linkEmojiController = TextEditingController(text: '📥');
  int _linkSelectedColor = 0xFF4FC3F7; // Light Blue
  bool _isDownloadingLink = false;

  // Local File Tab State
  final _fileFormKey = GlobalKey<FormState>();
  PlatformFile? _selectedFile;
  final _fileTitleController = TextEditingController();
  final _fileCategoryController = TextEditingController(text: 'Local');
  final _fileEmojiController = TextEditingController(text: '📂');
  int _fileSelectedColor = 0xFFF06292; // Pink
  bool _isSavingFile = false;

  final List<String> _emojiPreset = ['🔊', '😂', '🔥', '🎉', '😱', '👀', '🤡', '🎮', '🎵', '💀', '💥', '🐶', '🐱', '⚡', '🤖'];
  final List<int> _colorPreset = [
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

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    _urlController.dispose();
    _linkTitleController.dispose();
    _linkCategoryController.dispose();
    _linkEmojiController.dispose();
    _fileTitleController.dispose();
    _fileCategoryController.dispose();
    _fileEmojiController.dispose();
    super.dispose();
  }

  // Play/Pause preview stream of search results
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

  // Trigger download of a searched sound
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

  // Perform search on MyInstants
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

  // Handle direct Link submission
  Future<void> _submitLink() async {
    if (!_linkFormKey.currentState!.validate()) return;

    setState(() {
      _isDownloadingLink = true;
    });

    final inputUrl = _urlController.text.trim();
    String downloadUrl = inputUrl;
    String finalTitle = _linkTitleController.text.trim();

    try {
      // If the URL is a MyInstants page (not direct mp3 link), parse it first
      if (inputUrl.contains('myinstants.com') && !inputUrl.endsWith('.mp3')) {
        final myInstantsService = ref.read(myInstantsServiceProvider);
        final parsed = await myInstantsService.parseSoundPage(inputUrl);
        if (parsed == null) {
          throw Exception('Failed to extract audio from MyInstants page URL.');
        }
        downloadUrl = parsed.mp3Url;
        if (finalTitle.isEmpty) {
          finalTitle = parsed.title;
        }
      }

      if (finalTitle.isEmpty) {
        finalTitle = 'Downloaded Sound';
      }

      await ref.read(soundboardControllerProvider.notifier).downloadRemoteSound(
        downloadUrl: downloadUrl,
        title: finalTitle,
        category: _linkCategoryController.text.trim().isEmpty 
            ? 'Downloads' 
            : _linkCategoryController.text.trim(),
        colorValue: _linkSelectedColor,
        emoji: _linkEmojiController.text.trim().isEmpty 
            ? '📥' 
            : _linkEmojiController.text.trim(),
        originalSourceUrl: inputUrl,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Sound downloaded and added!'), backgroundColor: Colors.green),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error downloading from URL: $e'), backgroundColor: Colors.redAccent),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isDownloadingLink = false;
        });
      }
    }
  }

  // Pick local file
  Future<void> _pickFile() async {
    try {
      final result = await FilePicker.pickFiles(
        type: FileType.audio,
        allowMultiple: false,
      );

      if (result != null && result.files.isNotEmpty) {
        final file = result.files.first;
        setState(() {
          _selectedFile = file;
          // Set default title based on filename
          final baseName = file.name.split('.').first;
          _fileTitleController.text = baseName;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open file picker')),
        );
      }
    }
  }

  // Save local file
  Future<void> _submitFile() async {
    if (_selectedFile == null || _selectedFile!.path == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a local audio file first.')),
      );
      return;
    }

    if (!_fileFormKey.currentState!.validate()) return;

    setState(() {
      _isSavingFile = true;
    });

    try {
      final title = _fileTitleController.text.trim();
      await ref.read(soundboardControllerProvider.notifier).addLocalSound(
        sourceFilePath: _selectedFile!.path!,
        title: title.isEmpty ? 'Local Sound' : title,
        category: _fileCategoryController.text.trim().isEmpty 
            ? 'Local' 
            : _fileCategoryController.text.trim(),
        colorValue: _fileSelectedColor,
        emoji: _fileEmojiController.text.trim().isEmpty 
            ? '📂' 
            : _fileEmojiController.text.trim(),
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Local file added successfully!'), backgroundColor: Colors.green),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saving file: $e'), backgroundColor: Colors.redAccent),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSavingFile = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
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
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Add New Sound',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.white54),
                  onPressed: () {
                    // Stop preview before closing
                    ref.read(myInstantsSearchControllerProvider.notifier).stopPreview();
                    Navigator.pop(context);
                  },
                ),
              ],
            ),
          ),

          // Custom styled Tab Bar
          TabBar(
            controller: _tabController,
            indicatorColor: Colors.purpleAccent,
            indicatorSize: TabBarIndicatorSize.tab,
            labelColor: Colors.purpleAccent,
            unselectedLabelColor: Colors.white38,
            labelStyle: const TextStyle(fontWeight: FontWeight.bold),
            onTap: (_) {
              // Stop preview if user tabs away
              ref.read(myInstantsSearchControllerProvider.notifier).stopPreview();
            },
            tabs: const [
              Tab(icon: Icon(Icons.search), text: 'Search Instants'),
              Tab(icon: Icon(Icons.link), text: 'Web Link'),
              Tab(icon: Icon(Icons.upload_file), text: 'Local File'),
            ],
          ),

          // Tab content
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildSearchTab(),
                _buildLinkTab(),
                _buildFileTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- SEARCH TAB ---
  Widget _buildSearchTab() {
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
                  decoration: InputDecoration(
                    hintText: 'Search myinstants.com...',
                    hintStyle: const TextStyle(color: Colors.white30),
                    prefixIcon: const Icon(Icons.search, color: Colors.white54),
                    filled: true,
                    fillColor: Colors.white.withValues(alpha: 0.04),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(color: Colors.purpleAccent, width: 1.2),
                    ),
                    contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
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

  // --- LINK TAB ---
  Widget _buildLinkTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Form(
        key: _linkFormKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Enter a direct MP3 download link or a sound page link from myinstants.com.',
              style: TextStyle(color: Colors.white54, fontSize: 13),
            ),
            const SizedBox(height: 20),

            // URL input
            TextFormField(
              controller: _urlController,
              style: const TextStyle(color: Colors.white),
              keyboardType: TextInputType.url,
              decoration: _getInputDecoration('Audio Link / MyInstants URL', Icons.link),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter a URL';
                }
                if (!value.startsWith('http://') && !value.startsWith('https://')) {
                  return 'Must start with http:// or https://';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Title input (optional if MyInstants URL, required if general URL)
            TextFormField(
              controller: _linkTitleController,
              style: const TextStyle(color: Colors.white),
              decoration: _getInputDecoration('Sound Name (Optional for MyInstants links)', Icons.title),
            ),
            const SizedBox(height: 16),

            // Emoji & Category Row
            Row(
              children: [
                Expanded(
                  flex: 1,
                  child: TextFormField(
                    controller: _linkEmojiController,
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
                  child: TextFormField(
                    controller: _linkCategoryController,
                    style: const TextStyle(color: Colors.white),
                    decoration: _getInputDecoration('Category', Icons.category),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Emojis Presets
            _buildEmojiPresets((emoji) {
              setState(() => _linkEmojiController.text = emoji);
            }),
            const SizedBox(height: 20),

            // Color selection
            const Text('Button Color', style: TextStyle(color: Colors.white70, fontSize: 13)),
            const SizedBox(height: 8),
            _buildColorPresets(_linkSelectedColor, (color) {
              setState(() => _linkSelectedColor = color);
            }),

            const SizedBox(height: 32),

            ElevatedButton(
              onPressed: _isDownloadingLink ? null : _submitLink,
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(_linkSelectedColor),
                foregroundColor: Colors.black87,
                textStyle: const TextStyle(fontWeight: FontWeight.bold),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: _isDownloadingLink
                  ? const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(color: Colors.black87, strokeWidth: 2),
                        ),
                        SizedBox(width: 12),
                        Text('Downloading Audio...'),
                      ],
                    )
                  : const Text('Download & Add to Board'),
            ),
          ],
        ),
      ),
    );
  }

  // --- FILE TAB ---
  Widget _buildFileTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Form(
        key: _fileFormKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Selection panel
            GestureDetector(
              onTap: _pickFile,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 24),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.03),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: _selectedFile != null ? Color(_fileSelectedColor) : Colors.white10,
                    style: BorderStyle.solid,
                    width: _selectedFile != null ? 1.5 : 1,
                  ),
                ),
                child: Column(
                  children: [
                    Icon(
                      _selectedFile != null ? Icons.check_circle_outline : Icons.cloud_upload_outlined,
                      size: 48,
                      color: _selectedFile != null ? Color(_fileSelectedColor) : Colors.white38,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _selectedFile != null ? 'File Selected Successfully!' : 'Click to Browse MP3 file',
                      style: TextStyle(
                        color: _selectedFile != null ? Colors.white : Colors.white70,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    if (_selectedFile != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        _selectedFile!.name,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.white30, fontSize: 13),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Title input
            TextFormField(
              controller: _fileTitleController,
              style: const TextStyle(color: Colors.white),
              decoration: _getInputDecoration('Sound Name', Icons.title),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter a sound name';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Emoji & Category Row
            Row(
              children: [
                Expanded(
                  flex: 1,
                  child: TextFormField(
                    controller: _fileEmojiController,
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
                  child: TextFormField(
                    controller: _fileCategoryController,
                    style: const TextStyle(color: Colors.white),
                    decoration: _getInputDecoration('Category', Icons.category),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Emoji presets
            _buildEmojiPresets((emoji) {
              setState(() => _fileEmojiController.text = emoji);
            }),
            const SizedBox(height: 20),

            // Color selection
            const Text('Button Color', style: TextStyle(color: Colors.white70, fontSize: 13)),
            const SizedBox(height: 8),
            _buildColorPresets(_fileSelectedColor, (color) {
              setState(() => _fileSelectedColor = color);
            }),

            const SizedBox(height: 32),

            ElevatedButton(
              onPressed: _isSavingFile ? null : _submitFile,
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(_fileSelectedColor),
                foregroundColor: Colors.black87,
                textStyle: const TextStyle(fontWeight: FontWeight.bold),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: _isSavingFile
                  ? const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(color: Colors.black87, strokeWidth: 2),
                        ),
                        SizedBox(width: 12),
                        Text('Saving Sound File...'),
                      ],
                    )
                  : const Text('Upload & Add to Board'),
            ),
          ],
        ),
      ),
    );
  }

  // --- REUSABLE UI BUILDERS ---
  Widget _buildEmojiPresets(Function(String) onSelect) {
    return SizedBox(
      height: 36,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _emojiPreset.length,
        itemBuilder: (context, index) {
          return GestureDetector(
            onTap: () => onSelect(_emojiPreset[index]),
            child: Container(
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 10),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.04),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(_emojiPreset[index], style: const TextStyle(fontSize: 18)),
            ),
          );
        },
      ),
    );
  }

  Widget _buildColorPresets(int selectedVal, Function(int) onSelect) {
    return SizedBox(
      height: 40,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _colorPreset.length,
        itemBuilder: (context, index) {
          final colVal = _colorPreset[index];
          final isSelected = colVal == selectedVal;
          return GestureDetector(
            onTap: () => onSelect(colVal),
            child: Container(
              margin: const EdgeInsets.only(right: 8),
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: Color(colVal),
                shape: BoxShape.circle,
                border: isSelected 
                    ? Border.all(color: Colors.white, width: 2.5) 
                    : null,
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: Color(colVal).withValues(alpha: 0.5),
                          blurRadius: 6,
                        )
                      ]
                    : null,
              ),
            ),
          );
        },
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
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Colors.purpleAccent, width: 1.2),
      ),
      contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
    );
  }
}
