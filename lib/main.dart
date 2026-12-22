
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/providers/app_settings_provider.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/presentation/welcome_screen.dart';
import 'features/chat/presentation/chat_screen.dart';
import 'features/communities/presentation/communities_screen.dart';
import 'features/home/presentation/home_screen.dart';
import 'features/notifications/presentation/notifications_screen.dart';
import 'features/posts/presentation/create_post_sheet.dart';
import 'features/profile/presentation/profile_screen.dart';
import 'features/search/presentation/discover_screen.dart';
import 'features/settings/presentation/settings_hub_screen.dart';
import 'shared/widgets/nadeem_bottom_nav.dart';

const String kSupabaseUrl = String.fromEnvironment(
  'SUPABASE_URL',
  defaultValue: 'https://YOUR_PROJECT.supabase.co',
);

const String kSupabaseAnonKey = String.fromEnvironment(
  'SUPABASE_ANON_KEY',
  defaultValue: 'YOUR_SUPABASE_ANON_KEY',
);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final hasSupabaseConfig =
      kSupabaseUrl.isNotEmpty &&
      kSupabaseAnonKey.isNotEmpty &&
      !kSupabaseUrl.contains('YOUR_PROJECT') &&
      !kSupabaseAnonKey.contains('YOUR_SUPABASE');

  if (hasSupabaseConfig) {
    await Supabase.initialize(
      url: kSupabaseUrl,
      publishableKey: kSupabaseAnonKey,
    );
  }

  runApp(const ProviderScope(child: NadeemApp()));
}

class NadeemApp extends ConsumerWidget {
  const NadeemApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(appSettingsProvider);

    return MaterialApp(
      title: 'NADEEM',
      debugShowCheckedModeBanner: false,
      locale: settings.locale,
      supportedLocales: const [
        Locale('ar'),
        Locale('en'),
      ],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: AppTheme.lightTheme(),
      darkTheme: AppTheme.darkTheme(),
      themeMode: settings.themeMode,
      builder: (context, child) {
        final media = MediaQuery.of(context);

        return MediaQuery(
          data: media.copyWith(
            textScaler: TextScaler.linear(settings.textScale),
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: const NadeemShell(),
    );
  }
}

class NadeemShell extends ConsumerStatefulWidget {
  const NadeemShell({super.key});

  @override
  ConsumerState<NadeemShell> createState() => _NadeemShellState();
}

class _NadeemShellState extends ConsumerState<NadeemShell> {
  int _index = 0;
  bool _showWelcome = false;

  Future<void> _openCreatePost() async {
    final created = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const CreatePostSheet(),
    );

    if (created == true && mounted) {
      setState(() => _index = 0);
    }
  }

  void _openNotifications() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const NotificationsScreen(),
      ),
    );
  }

  void _openSettings() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const SettingsHubScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_showWelcome) {
      return WelcomeScreen(
        onSkipToPreview: () {
          setState(() => _showWelcome = false);
        },
      );
    }

    final isAr =
        ref.watch(appSettingsProvider).locale.languageCode == 'ar';

    final pages = [
      HomeScreen(
        onOpenNotifications: _openNotifications,
        onOpenSearch: () => setState(() => _index = 1),
      ),
      const DiscoverScreen(),
      const CommunitiesScreen(),
      const ChatScreen(),
      ProfileScreen(
        onOpenSettings: _openSettings,
      ),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: pages,
      ),
      bottomNavigationBar: NadeemBottomNav(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
        onCreateTap: _openCreatePost,
        unreadMessages: 4,
        isArabic: isAr,
      ),
    );
  }
}
