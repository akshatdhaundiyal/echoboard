import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:echoboard/features/soundboard/presentation/controllers/myinstants_search_controller.dart';
import 'package:echoboard/features/soundboard/presentation/widgets/add_sound_dialog/search_instants_tab.dart';
import 'package:echoboard/features/soundboard/presentation/widgets/add_sound_dialog/web_link_tab.dart';
import 'package:echoboard/features/soundboard/presentation/widgets/add_sound_dialog/local_file_tab.dart';

class AddSoundDialog extends ConsumerStatefulWidget {
  const AddSoundDialog({super.key});

  @override
  ConsumerState<AddSoundDialog> createState() => _AddSoundDialogState();
}

class _AddSoundDialogState extends ConsumerState<AddSoundDialog> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Container(
        height: (MediaQuery.of(context).size.height * 0.85 - bottomInset).clamp(300.0, MediaQuery.of(context).size.height * 0.85),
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
              children: const [
                SearchInstantsTab(),
                WebLinkTab(),
                LocalFileTab(),
              ],
            ),
          ),
        ],
      ),
      ),
    );
  }
}
