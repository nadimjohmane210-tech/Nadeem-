import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/providers/app_settings_provider.dart';
import '../../../services/sound_service.dart';

class SettingsHubScreen extends ConsumerWidget {
  const SettingsHubScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(appSettingsProvider);
    final notifier = ref.read(appSettingsProvider.notifier);
    final isAr = settings.locale.languageCode == 'ar';

    return Scaffold(
      appBar: AppBar(
        title: Text(isAr ? 'الإعدادات' : 'Settings'),
        flexibleSpace: Container(
          decoration: const BoxDecoration(gradient: AppColors.headerGradient),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isAr ? 'اللغة' : 'Language',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 10),
                  SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(value: 'ar', label: Text('العربية')),
                      ButtonSegment(value: 'en', label: Text('English')),
                    ],
                    selected: {settings.locale.languageCode},
                    onSelectionChanged: (v) =>
                        notifier.setLocale(Locale(v.first)),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isAr ? 'المظهر' : 'Theme',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 10),
                  SegmentedButton<ThemeMode>(
                    segments: [
                      ButtonSegment(
                        value: ThemeMode.system,
                        label: Text(isAr ? 'تلقائي' : 'Auto'),
                      ),
                      ButtonSegment(
                        value: ThemeMode.light,
                        label: Text(isAr ? 'فاتح' : 'Light'),
                      ),
                      ButtonSegment(
                        value: ThemeMode.dark,
                        label: Text(isAr ? 'داكن' : 'Dark'),
                      ),
                    ],
                    selected: {settings.themeMode},
                    onSelectionChanged: (v) => notifier.setThemeMode(v.first),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isAr
                        ? 'حجم الخط: ${settings.textScale.toStringAsFixed(2)}x'
                        : 'Text scale: ${settings.textScale.toStringAsFixed(2)}x',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  Slider(
                    min: 0.85,
                    max: 1.35,
                    value: settings.textScale,
                    onChanged: notifier.setTextScale,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  title: Text(isAr ? 'تباين عالٍ' : 'High contrast'),
                  value: settings.highContrast,
                  onChanged: notifier.setHighContrast,
                ),
                SwitchListTile(
                  title: Text(isAr ? 'تقليل الحركة' : 'Reduced motion'),
                  value: settings.reducedMotion,
                  onChanged: notifier.setReducedMotion,
                ),
                ListTile(
                  leading: const Icon(
                    Icons.volume_up_rounded,
                    color: AppColors.tealPrimary,
                  ),
                  title: Text(isAr ? 'اختبار نغمة الإشعار' : 'Test notification sound'),
                  onTap: SoundService.playNotification,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
