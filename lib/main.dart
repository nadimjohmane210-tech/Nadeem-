import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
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

final GlobalKey<_NadeemBootstrapState> _bootstrapKey =
    GlobalKey<_NadeemBootstrapState>();

void main() {
  runZonedGuarded(() {
    WidgetsFlutterBinding.ensureInitialized();
    PlatformDispatcher.instance.onError = (error, stackTrace) {
      debugPrint('NADEEM platform error: $error');
      debugPrintStack(stackTrace: stackTrace);
      _bootstrapKey.currentState?.showError(error.toString());
      return true;
    };
    ErrorWidget.builder = (details) {
      return StartupFailureApp(error: details.exceptionAsString());
    };
    FlutterError.onError = (details) {
      FlutterError.presentError(details);
      _bootstrapKey.currentState?.showError(details.exceptionAsString());
    };

    try {
      runApp(NadeemBootstrap(key: _bootstrapKey));
    } catch (error, stackTrace) {
      debugPrint('NADEEM runApp error: $error');
      debugPrintStack(stackTrace: stackTrace);
      runApp(StartupFailureApp(error: error.toString()));
    }
  }, (error, stackTrace) {
    debugPrint('NADEEM uncaught error: $error');
    debugPrintStack(stackTrace: stackTrace);
    _bootstrapKey.currentState?.showError(error.toString());
  });
}

class NadeemBootstrap extends StatefulWidget {
  const NadeemBootstrap({super.key});

  @override
  State<NadeemBootstrap> createState() => _NadeemBootstrapState();
}

class _NadeemBootstrapState extends State<NadeemBootstrap> {
  String? _error;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _initializeSupabase();
  }

  Future<void> _initializeSupabase() async {
    final uri = Uri.tryParse(kSupabaseUrl.trim());
    if (uri == null ||
        (uri.scheme != 'https' && uri.scheme != 'http') ||
        uri.host.isEmpty ||
        kSupabaseAnonKey.trim().isEmpty ||
        kSupabaseUrl.contains('YOUR_PROJECT') ||
        kSupabaseAnonKey.contains('YOUR_SUPABASE')) {
      _error = 'Supabase credentials are missing or invalid. Configure '
          'SUPABASE_URL and SUPABASE_ANON_KEY to continue.';
      return;
    }

    try {
      await Supabase.initialize(
        url: kSupabaseUrl,
        publishableKey: kSupabaseAnonKey,
      ).timeout(const Duration(seconds: 8));
      if (mounted) {
        setState(() => _initialized = true);
      }
    } catch (error, stackTrace) {
      debugPrint('NADEEM startup error: $error');
      debugPrintStack(stackTrace: stackTrace);
      if (mounted) {
        setState(() {
          _error = 'Unable to connect to Supabase. Check your connection '
              'and app configuration.\n\n$error';
        });
      }
    }
  }

  void showError(String message) {
    if (!mounted) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        setState(() => _error = message);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final error = _error;
    if (error != null) {
      return StartupFailureApp(error: error);
    }
    if (!_initialized) {
      return const NadeemSplashScreen();
    }
    return const ProviderScope(child: NadeemApp());
  }
}

class StartupFailureApp extends StatelessWidget {
  final String error;

  const StartupFailureApp({super.key, required this.error});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NADEEM',
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: const Color(0xFFF3FAFA),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const NadeemLogo(size: 96),
                const SizedBox(height: 24),
                const Text(
                  'تعذر تشغيل التطبيق',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF006D75),
                  ),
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

class NadeemSplashScreen extends StatelessWidget {
  const NadeemSplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'NADEEM',
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF00AEB5), Color(0xFF005D66)],
            ),
          ),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                NadeemLogo(size: 164),
                SizedBox(height: 28),
                Text(
                  'NADEEM',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 4,
                  ),
                ),
                SizedBox(height: 32),
                SizedBox(
                  width: 30,
                  height: 30,
                  child: CircularProgressIndicator(
                    strokeWidth: 3,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class NadeemLogo extends StatelessWidget {
  final double size;

  const NadeemLogo({super.key, required this.size});

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(painter: _NadeemLogoPainter()),
    );
  }
}

class _NadeemLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final radius = size.width * 0.2;
    final background = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF00C8CA), Color(0xFF006D75)],
      ).createShader(rect);
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, Radius.circular(radius)),
      background,
    );

    final scale = size.width;
    final people = [
      (Offset(0.29 * scale, 0.31 * scale), const Color(0xFF00C9F0)),
      (Offset(0.50 * scale, 0.24 * scale), const Color(0xFFD52BFF)),
      (Offset(0.71 * scale, 0.31 * scale), const Color(0xFFFFA51D)),
    ];
    for (final (center, color) in people) {
      canvas.drawCircle(
        center,
        scale * 0.075,
        Paint()..color = color,
      );
    }

    final mark = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = scale * 0.13
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final path = Path()
      ..moveTo(scale * 0.25, scale * 0.76)
      ..lineTo(scale * 0.37, scale * 0.46)
      ..lineTo(scale * 0.65, scale * 0.72)
      ..lineTo(scale * 0.76, scale * 0.45);
    canvas.drawPath(path, mark);

    final accents = [
      (const Color(0xFF00C9F0), Path()
        ..moveTo(scale * 0.16, scale * 0.48)
        ..quadraticBezierTo(
          scale * 0.19,
          scale * 0.39,
          scale * 0.32,
          scale * 0.42,
        )),
      (const Color(0xFFD52BFF), Path()
        ..moveTo(scale * 0.39, scale * 0.41)
        ..quadraticBezierTo(
          scale * 0.50,
          scale * 0.34,
          scale * 0.61,
          scale * 0.41,
        )),
      (const Color(0xFFFFA51D), Path()
        ..moveTo(scale * 0.68, scale * 0.42)
        ..quadraticBezierTo(
          scale * 0.82,
          scale * 0.38,
          scale * 0.85,
          scale * 0.49,
        )),
    ];
    for (final (color, accent) in accents) {
      canvas.drawPath(
        accent,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = scale * 0.055
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _NadeemLogoPainter oldDelegate) => false;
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
