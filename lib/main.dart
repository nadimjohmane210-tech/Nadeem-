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

const String _supabaseUrl = String.fromEnvironment('SUPABASE_URL');
const String _supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (_supabaseUrl.isNotEmpty && _supabaseAnonKey.isNotEmpty) {
    await Supabase.initialize(
      url: _supabaseUrl,
      anonKey: _supabaseAnonKey,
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
      theme: AppTheme.lightTheme(),
      darkTheme: AppTheme.darkTheme(),
      themeMode: settings.themeMode,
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
      builder: (context, child) {
        final mediaQuery = MediaQuery.of(context);
        return MediaQuery(
          data: mediaQuery.copyWith(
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
  int _currentIndex = 0;
  bool _showWelcome = true;

  void _openSettings() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const SettingsHubScreen()),
    );
  }

  void _openNotifications() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const NotificationsScreen()),
    );
  }

  void _openCreatePost() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const CreatePostSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isAr = ref.watch(appSettingsProvider).locale.languageCode == 'ar';

    final hasSession = () {
      try {
        return Supabase.instance.client.auth.currentSession != null;
      } catch (_) {
        return false;
      }
    }();

    if (_showWelcome && !hasSession) {
      return WelcomeScreen(
        onSkipToPreview: () => setState(() => _showWelcome = false),
      );
    }

    final pages = [
      HomeScreen(
        onOpenNotifications: _openNotifications,
        onOpenSearch: () => setState(() => _currentIndex = 1),
      ),
      const DiscoverScreen(),
      const CommunitiesScreen(),
      const ChatScreen(),
      ProfileScreen(onOpenSettings: _openSettings),
    ];

    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: pages),
      bottomNavigationBar: NadeemBottomNav(
        currentIndex: _currentIndex,
        onTap: (i) => setState(() => _currentIndex = i),
        onCreateTap: _openCreatePost,
        unreadMessages: 4,
        isArabic: isAr,
      ),
    );
  }
}
