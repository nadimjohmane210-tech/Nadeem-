import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/providers/app_settings_provider.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isAr = ref.watch(appSettingsProvider).locale.languageCode == 'ar';

    final items = [
      (
        isAr ? 'أعجب سارة بمنشورك' : 'Sara liked your post',
        isAr ? 'منذ 5 دقائق' : '5m ago',
        Icons.favorite_rounded,
        AppColors.charOrange,
      ),
      (
        isAr ? 'بدأ أحمد بمتابعتك' : 'Ahmed started following you',
        isAr ? 'منذ 22 دقيقة' : '22m ago',
        Icons.person_add_rounded,
        AppColors.tealPrimary,
      ),
      (
        isAr ? 'تعليق جديد في مجتمع Flutter' : 'New reply in Flutter community',
        isAr ? 'منذ ساعة' : '1h ago',
        Icons.chat_bubble_rounded,
        AppColors.charBlue,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(isAr ? 'الإشعارات' : 'Notifications'),
        flexibleSpace: Container(
          decoration: const BoxDecoration(gradient: AppColors.headerGradient),
        ),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(14),
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (context, i) {
          final item = items[i];
          return Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: item.$4.withOpacity(0.15),
                child: Icon(item.$3, color: item.$4),
              ),
              title: Text(item.$1, style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Text(item.$2, style: const TextStyle(fontSize: 12)),
            ),
          );
        },
      ),
    );
  }
}
