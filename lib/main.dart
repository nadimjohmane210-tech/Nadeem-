import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';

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

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    debugPrint('NADEEM FLUTTER ERROR: ${details.exception}');
    debugPrintStack(stackTrace: details.stack);
  };

  ErrorWidget.builder = (details) {
    return StartupFailureWidget(
      error: details.exceptionAsString(),
    );
  };

  PlatformDispatcher.instance.onError = (error, stackTrace) {
    debugPrint('NADEEM PLATFORM ERROR: $error');
    debugPrintStack(stackTrace: stackTrace);

    runApp(StartupFailureApp(error: error.toString()));
    return true;
  };

  try {
    await Firebase.initializeApp();
    runApp(const ProviderScope(child: NadeemApp()));
  } catch (error, stackTrace) {
    debugPrint('NADEEM STARTUP ERROR: $error');
    debugPrintStack(stackTrace: stackTrace);
    runApp(StartupFailureApp(error: error.toString()));
  }
}

class StartupFailureWidget extends StatelessWidget {
  final String error;

  const StartupFailureWidget({super.key, required this.error});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFF3FAFA),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: SelectableText(
            'حدث خطأ أثناء تشغيل NADEEM:\n\n$error',
            textAlign: TextAlign.center,
            textDirection: TextDirection.ltr,
          ),
        ),
      ),
    );
  }
}

class StartupFailureApp extends StatelessWidget {
  final String error;

  const StartupFailureApp({super.key, required this.error});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: const Color(0xFFF3FAFA),
        body: StartupFailureWidget(error: error),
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
      ProfileScreen(onOpenSettings: _openSettings),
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
