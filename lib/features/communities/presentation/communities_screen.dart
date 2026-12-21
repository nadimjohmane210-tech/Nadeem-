import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/providers/app_settings_provider.dart';

class CommunitiesScreen extends ConsumerStatefulWidget {
  const CommunitiesScreen({super.key});

  @override
  ConsumerState<CommunitiesScreen> createState() => _CommunitiesScreenState();
}

class _CommunitiesScreenState extends ConsumerState<CommunitiesScreen> {
  final Set<int> _joined = {0};

  final _communities = const [
    (
      'مطورو Flutter العرب',
      'Arab Flutter Devs',
      '18.2K',
      AppColors.tealPrimary,
    ),
    (
      'نادي التصميم والهوية',
      'Design & Brand Club',
      '9.6K',
      AppColors.charPurple,
    ),
    (
      'رواد الأعمال والتقنية',
      'Tech & Founders',
      '14.1K',
      AppColors.charBlue,
    ),
    (
      'القراءة والكتابة',
      'Reading Circle',
      '6.4K',
      AppColors.charOrange,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final isAr = ref.watch(appSettingsProvider).locale.languageCode == 'ar';

    return Scaffold(
      appBar: AppBar(
        title: Text(isAr ? 'المجتمعات' : 'Communities'),
        flexibleSpace: Container(
          decoration: const BoxDecoration(gradient: AppColors.headerGradient),
        ),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(14),
        itemCount: _communities.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, i) {
          final item = _communities[i];
          final joined = _joined.contains(i);

          return Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 26,
                    backgroundColor: item.$4.withOpacity(0.16),
                    child: Icon(Icons.groups_rounded, color: item.$4, size: 28),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isAr ? item.$1 : item.$2,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          isAr ? '${item.$3} عضو' : '${item.$3} members',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.lightMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  joined
                      ? OutlinedButton(
                          onPressed: () => setState(() => _joined.remove(i)),
                          child: Text(isAr ? 'منضم' : 'Joined'),
                        )
                      : FilledButton(
                          onPressed: () => setState(() => _joined.add(i)),
                          child: Text(isAr ? 'انضمام' : 'Join'),
                        ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
