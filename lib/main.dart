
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

  try {
    if (kSupabaseUrl.contains('YOUR_PROJECT') ||
        kSupabaseAnonKey.contains('YOUR_SUPABASE')) {
      throw Exception(
        'Supabase credentials are missing. Check GitHub Actions secrets.',
      );
    }

    await Supabase.initialize(
      url: kSupabaseUrl,
      anonKey: kSupabaseAnonKey,
    );

    runApp(const ProviderScope(child: NadeemApp()));
  } catch (error, stackTrace) {
    debugPrint('NADEEM startup error: $error');
    debugPrintStack(stackTrace: stackTrace);

    runApp(StartupFailureApp(error: error.toString()));
  }
}

class StartupFailureApp extends StatelessWidget {
  final String error;

  const StartupFailureApp({
    super.key,
    required this.error,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: const Color(0xFFF3FAFA),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.cloud_off,
                  size: 64,
                  color: Color(0xFF008B94),
                ),
                const SizedBox(height: 20),
                const Text(
                  'NADEEM',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF008B94),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'تعذر تشغيل التطبيق',
                  style: TextStyle(fontSize: 20),
                ),
                const SizedBox(height: 12),
                SelectableText(
                  error,
                  textAlign: TextAlign.center,
                  textDirection: TextDirection.ltr,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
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
  int _feedRevision = 0;
  bool _showWelcome = false;

  Future<void> _openCreatePost() async {
    final created = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const CreatePostSheet(),
    );

    if (created == true && mounted) {
      setState(() {
        _index = 0;
        _feedRevision++;
      });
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
        key: ValueKey(_feedRevision),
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
