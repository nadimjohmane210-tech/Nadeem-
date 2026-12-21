import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/providers/app_settings_provider.dart';
import '../../../services/auth_service.dart';

class ProfileScreen extends ConsumerWidget {
  final VoidCallback onOpenSettings;

  const ProfileScreen({super.key, required this.onOpenSettings});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isAr = ref.watch(appSettingsProvider).locale.languageCode == 'ar';
    final user = AuthService().currentUser;
    final displayName =
        user?.userMetadata?['full_name']?.toString() ??
        (isAr ? 'مستخدم نديم' : 'Nadeem User');
    final handle = user?.userMetadata?['username']?.toString() ?? 'nadeem_user';

    return Scaffold(
      appBar: AppBar(
        title: Text(isAr ? 'حسابي' : 'Profile'),
        flexibleSpace: Container(
          decoration: const BoxDecoration(gradient: AppColors.headerGradient),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_rounded),
            onPressed: onOpenSettings,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Container(
                    width: 84,
                    height: 84,
                    decoration: const BoxDecoration(
                      gradient: AppColors.headerGradient,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        displayName.characters.first,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 34,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    displayName,
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                  ),
                  Text(
                    '@$handle',
                    style: const TextStyle(color: AppColors.lightMuted),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _Stat(label: isAr ? 'منشورات' : 'Posts', value: '18'),
                      _Stat(label: isAr ? 'متابَعون' : 'Followers', value: '342'),
                      _Stat(label: isAr ? 'متابَعة' : 'Following', value: '129'),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: const Icon(Icons.tune_rounded, color: AppColors.tealPrimary),
              title: Text(isAr ? 'الإعدادات والتفضيلات' : 'Settings & Preferences'),
              subtitle: Text(
                isAr
                    ? 'اللغة، المظهر، حجم الخط، والأصوات'
                    : 'Language, theme, text scale, and sounds',
              ),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: onOpenSettings,
            ),
          ),
          if (user != null) ...[
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => AuthService().signOut(),
              icon: const Icon(Icons.logout_rounded),
              label: Text(isAr ? 'تسجيل الخروج' : 'Sign out'),
            ),
          ],
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final String value;

  const _Stat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
        Text(label, style: const TextStyle(fontSize: 12, color: AppColors.lightMuted)),
      ],
    );
  }
}
