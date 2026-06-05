import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:echoboard/features/soundboard/data/repositories/myinstants_service.dart';
import 'package:echoboard/features/soundboard/presentation/controllers/soundboard_controller.dart';
import 'package:echoboard/core/theme/design_tokens.dart';

class WebLinkTab extends ConsumerStatefulWidget {
  const WebLinkTab({super.key});

  @override
  ConsumerState<WebLinkTab> createState() => _WebLinkTabState();
}

class _WebLinkTabState extends ConsumerState<WebLinkTab> {
  final _linkFormKey = GlobalKey<FormState>();
  final _urlController = TextEditingController();
  final _linkTitleController = TextEditingController();
  final _linkCategoryController = TextEditingController(text: 'Downloads');
  final _linkEmojiController = TextEditingController(text: '📥');
  int _linkSelectedColor = AppPresets.colors.first;
  bool _isDownloadingLink = false;

  @override
  void dispose() {
    _urlController.dispose();
    _linkTitleController.dispose();
    _linkCategoryController.dispose();
    _linkEmojiController.dispose();
    super.dispose();
  }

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

  @override
  Widget build(BuildContext context) {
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
              decoration: const InputDecoration(
                labelText: 'Audio Link / MyInstants URL',
                prefixIcon: Icon(Icons.link, color: Colors.white30, size: 20),
              ),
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

            // Title input
            TextFormField(
              controller: _linkTitleController,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                labelText: 'Sound Name (Optional for MyInstants links)',
                prefixIcon: Icon(Icons.title, color: Colors.white30, size: 20),
              ),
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
                    decoration: const InputDecoration(
                      labelText: 'Emoji',
                      prefixIcon: Icon(Icons.emoji_emotions_outlined, color: Colors.white30, size: 20),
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
                    decoration: const InputDecoration(
                      labelText: 'Category',
                      prefixIcon: Icon(Icons.category, color: Colors.white30, size: 20),
                    ),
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

  Widget _buildEmojiPresets(Function(String) onSelect) {
    return SizedBox(
      height: 36,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: AppPresets.emojis.length,
        itemBuilder: (context, index) {
          return GestureDetector(
            onTap: () => onSelect(AppPresets.emojis[index]),
            child: Container(
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 10),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.04),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(AppPresets.emojis[index], style: const TextStyle(fontSize: 18)),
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
        itemCount: AppPresets.colors.length,
        itemBuilder: (context, index) {
          final colVal = AppPresets.colors[index];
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
}
