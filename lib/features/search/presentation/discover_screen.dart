import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/providers/app_settings_provider.dart';

class DiscoverScreen extends ConsumerStatefulWidget {
  const DiscoverScreen({super.key});

  @override
  ConsumerState<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends ConsumerState<DiscoverScreen> {
  final _searchCtrl = TextEditingController();
  String _query = '';

  final _topics = const [
    ('#نديم', '12.4K', AppColors.tealPrimary),
    ('#Flutter', '8.9K', AppColors.charBlue),
    ('#تصميم', '5.2K', AppColors.charPurple),
    ('#تقنية', '19.1K', AppColors.charOrange),
    ('#أدب_عربي', '4.7K', AppColors.tealDeep),
  ];

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isAr = ref.watch(appSettingsProvider).locale.languageCode == 'ar';
    final filtered = _topics
        .where((t) => t.$1.toLowerCase().contains(_query.toLowerCase()))
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(isAr ? 'استكشف' : 'Discover'),
        flexibleSpace: Container(
          decoration: const BoxDecoration(gradient: AppColors.headerGradient),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          TextField(
            controller: _searchCtrl,
            onChanged: (v) => setState(() => _query = v.trim()),
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search_rounded),
              hintText: isAr
                  ? 'ابحث عن وسوم، منشورات، أو أشخاص...'
                  : 'Search tags, posts, or people...',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            isAr ? 'الوسوم الرائجة' : 'Trending topics',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          ...filtered.map(
            (topic) => Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: topic.$3.withOpacity(0.15),
                  child: Icon(Icons.tag_rounded, color: topic.$3),
                ),
                title: Text(topic.$1, style: const TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text(
                  isAr ? '${topic.$2} منشور' : '${topic.$2} posts',
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
