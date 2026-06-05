import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import 'package:echoboard/features/soundboard/presentation/controllers/soundboard_controller.dart';
import 'package:echoboard/core/theme/design_tokens.dart';

class LocalFileTab extends ConsumerStatefulWidget {
  const LocalFileTab({super.key});

  @override
  ConsumerState<LocalFileTab> createState() => _LocalFileTabState();
}

class _LocalFileTabState extends ConsumerState<LocalFileTab> {
  final _fileFormKey = GlobalKey<FormState>();
  PlatformFile? _selectedFile;
  final _fileTitleController = TextEditingController();
  final _fileCategoryController = TextEditingController(text: 'Local');
  final _fileEmojiController = TextEditingController(text: '📂');
  int _fileSelectedColor = AppPresets.colors[1]; // Pink
  bool _isSavingFile = false;

  @override
  void dispose() {
    _fileTitleController.dispose();
    _fileCategoryController.dispose();
    _fileEmojiController.dispose();
    super.dispose();
  }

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
              decoration: const InputDecoration(
                labelText: 'Sound Name',
                prefixIcon: Icon(Icons.title, color: Colors.white30, size: 20),
              ),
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
                    controller: _fileCategoryController,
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
