import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runZonedGuarded(
    () async {
      WidgetsFlutterBinding.ensureInitialized();
      FlutterError.onError = (FlutterErrorDetails details) {
        FlutterError.presentError(details);
      };

      final prefs = await SharedPreferences.getInstance();
      final isArabic = prefs.getBool('nadeem_is_arabic') ?? true;
      final themeIndex = prefs.getInt('nadeem_theme_mode') ?? 1; // 0: auto, 1: light, 2: dark

      runApp(
        NadeemApp(
          initialArabic: isArabic,
          initialThemeIndex: themeIndex,
          prefs: prefs,
        ),
      );
    },
    (Object error, StackTrace stack) {
      debugPrint('NADEEM Unhandled Error: $error');
    },
  );
}

class NadeemColors {
  static const primary = Color(0xFF008B94);
  static const deep = Color(0xFF005F6B);
  static const glow = Color(0xFF19B5C2);
  static const sky = Color(0xFF42C7D6);
  static const lightBg = Color(0xFFF3FAFA);
  static const darkBg = Color(0xFF081417);
  static const darkCard = Color(0xFF0F2227);
}

class NadeemLogoMark extends StatelessWidget {
  final double size;
  final bool glassFrame;

  const NadeemLogoMark({super.key, this.size = 88, this.glassFrame = true});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: glassFrame
          ? BoxDecoration(
              borderRadius: BorderRadius.circular(size * 0.26),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [NadeemColors.glow, NadeemColors.primary, NadeemColors.deep],
              ),
              border: Border.all(color: Colors.white.withOpacity(0.65), width: 2),
              boxShadow: [
                BoxShadow(
                  color: NadeemColors.glow.withOpacity(0.45),
                  blurRadius: 18,
                  spreadRadius: 1,
                ),
              ],
            )
          : null,
      child: CustomPaint(painter: _NadeemMarkPainter()),
    );
  }
}

class _NadeemMarkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final pLeft = Paint()..color = const Color(0xFF38D6FF);
    final pMid = Paint()..color = const Color(0xFFC05CFF);
    final pRight = Paint()..color = const Color(0xFFFFB020);

    canvas.drawCircle(Offset(w * 0.30, h * 0.28), w * 0.085, pLeft);
    canvas.drawArc(
      Rect.fromCenter(center: Offset(w * 0.30, h * 0.46), width: w * 0.24, height: h * 0.20),
      math.pi,
      math.pi,
      true,
      pLeft,
    );

    canvas.drawCircle(Offset(w * 0.50, h * 0.22), w * 0.095, pMid);
    canvas.drawArc(
      Rect.fromCenter(center: Offset(w * 0.50, h * 0.43), width: w * 0.27, height: h * 0.22),
      math.pi,
      math.pi,
      true,
      pMid,
    );

    canvas.drawCircle(Offset(w * 0.71, h * 0.29), w * 0.082, pRight);
    canvas.drawArc(
      Rect.fromCenter(center: Offset(w * 0.71, h * 0.47), width: w * 0.23, height: h * 0.19),
      math.pi,
      math.pi,
      true,
      pRight,
    );

    final nPath = Path()
      ..moveTo(w * 0.24, h * 0.78)
      ..lineTo(w * 0.24, h * 0.46)
      ..quadraticBezierTo(w * 0.24, h * 0.41, w * 0.29, h * 0.43)
      ..lineTo(w * 0.66, h * 0.63)
      ..lineTo(w * 0.66, h * 0.42)
      ..quadraticBezierTo(w * 0.66, h * 0.37, w * 0.72, h * 0.38)
      ..quadraticBezierTo(w * 0.77, h * 0.39, w * 0.77, h * 0.45)
      ..lineTo(w * 0.77, h * 0.75)
      ..quadraticBezierTo(w * 0.77, h * 0.81, w * 0.71, h * 0.79)
      ..lineTo(w * 0.35, h * 0.59)
      ..lineTo(w * 0.35, h * 0.78)
      ..close();

    canvas.drawPath(nPath, Paint()..color = Colors.white);

    final starPaint = Paint()..color = const Color(0xFFFFE066);
    final sx = w * 0.83;
    final sy = h * 0.20;
    final star = Path()
      ..moveTo(sx, sy - w * 0.065)
      ..quadraticBezierTo(sx, sy, sx + w * 0.065, sy)
      ..quadraticBezierTo(sx, sy, sx, sy + w * 0.065)
      ..quadraticBezierTo(sx, sy, sx - w * 0.065, sy)
      ..quadraticBezierTo(sx, sy, sx, sy - w * 0.065);
    canvas.drawPath(star, starPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class NadeemApp extends StatefulWidget {
  final bool initialArabic;
  final int initialThemeIndex;
  final SharedPreferences prefs;

  const NadeemApp({
    super.key,
    required this.initialArabic,
    required this.initialThemeIndex,
    required this.prefs,
  });

  @override
  State<NadeemApp> createState() => _NadeemAppState();
}

class _NadeemAppState extends State<NadeemApp> {
  late bool _isArabic;
  late int _themeIndex;
  int _stage = 0; // 0: splash/welcome, 1: auth, 2: main app

  @override
  void initState() {
    super.initState();
    _isArabic = widget.initialArabic;
    _themeIndex = widget.initialThemeIndex;
  }

  ThemeMode get _themeMode {
    switch (_themeIndex) {
      case 1:
        return ThemeMode.light;
      case 2:
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  Future<void> _setLanguage(bool arabic) async {
    setState(() => _isArabic = arabic);
    await widget.prefs.setBool('nadeem_is_arabic', arabic);
  }

  Future<void> _setTheme(int index) async {
    setState(() => _themeIndex = index);
    await widget.prefs.setInt('nadeem_theme_mode', index);
  }

  void _cycleTheme() {
    final next = (_themeIndex + 1) % 3;
    _setTheme(next);
  }

  @override
  Widget build(BuildContext context) {
    final lightScheme = ColorScheme.fromSeed(
      seedColor: NadeemColors.primary,
      primary: NadeemColors.primary,
      secondary: NadeemColors.glow,
      surface: Colors.white,
      brightness: Brightness.light,
    );

    final darkScheme = ColorScheme.fromSeed(
      seedColor: NadeemColors.glow,
      primary: NadeemColors.glow,
      secondary: NadeemColors.sky,
      surface: NadeemColors.darkCard,
      brightness: Brightness.dark,
    );

    Widget home;
    if (_stage == 0) {
      home = WelcomeSplashScreen(
        isArabic: _isArabic,
        themeIndex: _themeIndex,
        onCycleTheme: _cycleTheme,
        onToggleLang: () => _setLanguage(!_isArabic),
        onOpenAuth: () => setState(() => _stage = 1),
        onSkipToApp: () => setState(() => _stage = 2),
      );
    } else if (_stage == 1) {
      home = AuthFlowScreen(
        isArabic: _isArabic,
        themeIndex: _themeIndex,
        onCycleTheme: _cycleTheme,
        onToggleLang: () => _setLanguage(!_isArabic),
        onBack: () => setState(() => _stage = 0),
        onDone: () => setState(() => _stage = 2),
      );
    } else {
      home = NadeemMainShell(
        isArabic: _isArabic,
        themeIndex: _themeIndex,
        prefs: widget.prefs,
        onLanguageChanged: _setLanguage,
        onThemeChanged: _setTheme,
        onCycleTheme: _cycleTheme,
        onLogout: () => setState(() => _stage = 0),
      );
    }

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'NADEEM',
      locale: Locale(_isArabic ? 'ar' : 'en'),
      supportedLocales: const [Locale('ar'), Locale('en')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      themeMode: _themeMode,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: lightScheme,
        scaffoldBackgroundColor: NadeemColors.lightBg,
        cardTheme: CardTheme(
          color: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: NadeemColors.primary.withOpacity(0.12)),
          ),
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: darkScheme,
        scaffoldBackgroundColor: NadeemColors.darkBg,
        cardTheme: CardTheme(
          color: NadeemColors.darkCard,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: NadeemColors.glow.withOpacity(0.18)),
          ),
        ),
      ),
      home: home,
    );
  }
}

IconData _themeIcon(int index) {
  switch (index) {
    case 1:
      return Icons.light_mode_rounded;
    case 2:
      return Icons.dark_mode_rounded;
    default:
      return Icons.brightness_auto_rounded;
  }
}

class WelcomeSplashScreen extends StatelessWidget {
  final bool isArabic;
  final int themeIndex;
  final VoidCallback onCycleTheme;
  final VoidCallback onToggleLang;
  final VoidCallback onOpenAuth;
  final VoidCallback onSkipToApp;

  const WelcomeSplashScreen({
    super.key,
    required this.isArabic,
    required this.themeIndex,
    required this.onCycleTheme,
    required this.onToggleLang,
    required this.onOpenAuth,
    required this.onSkipToApp,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: isDark
                ? [NadeemColors.darkBg, NadeemColors.deep, const Color(0xFF0A2A30)]
                : [NadeemColors.glow, NadeemColors.primary, NadeemColors.deep],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      onPressed: onCycleTheme,
                      icon: Icon(_themeIcon(themeIndex), color: Colors.white),
                      tooltip: isArabic ? 'تبديل المظهر' : 'Toggle theme',
                    ),
                    TextButton(
                      onPressed: onToggleLang,
                      child: Text(
                        isArabic ? 'EN' : 'العربية',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                const NadeemLogoMark(size: 112),
                const SizedBox(height: 18),
                const Text(
                  'NADEEM',
                  style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w900, letterSpacing: 1.5),
                ),
                const Text(
                  'نديم',
                  style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                Text(
                  isArabic ? 'الصديق ... دائماً' : 'The friend ... always',
                  style: const TextStyle(color: Colors.white70, fontSize: 15),
                ),
                const Spacer(),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: NadeemColors.deep,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    onPressed: onOpenAuth,
                    child: Text(
                      isArabic ? 'تسجيل الدخول / إنشاء حساب' : 'Sign In / Create Account',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                TextButton(
                  onPressed: onSkipToApp,
                  child: Text(
                    isArabic ? 'تخطي الآن ومعاينة الواجهة' : 'Skip now & preview',
                    style: const TextStyle(color: Colors.white),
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

class AuthFlowScreen extends StatefulWidget {
  final bool isArabic;
  final int themeIndex;
  final VoidCallback onCycleTheme;
  final VoidCallback onToggleLang;
  final VoidCallback onBack;
  final VoidCallback onDone;

  const AuthFlowScreen({
    super.key,
    required this.isArabic,
    required this.themeIndex,
    required this.onCycleTheme,
    required this.onToggleLang,
    required this.onBack,
    required this.onDone,
  });

  @override
  State<AuthFlowScreen> createState() => _AuthFlowScreenState();
}

class _AuthFlowScreenState extends State<AuthFlowScreen> {
  int _mode = 0; // 0: login, 1: register, 2: otp
  String _gender = 'male';
  bool _agreeTerms = true;
  final List<TextEditingController> _otpCtrls = List.generate(6, (_) => TextEditingController());

  @override
  void dispose() {
    for (final c in _otpCtrls) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ar = widget.isArabic;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: NadeemColors.primary,
        foregroundColor: Colors.white,
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: widget.onBack),
        title: Text(
          _mode == 0
              ? (ar ? 'تسجيل الدخول' : 'Sign In')
              : _mode == 1
                  ? (ar ? 'إنشاء حساب جديد' : 'Create Account')
                  : (ar ? 'تأكيد البريد الإلكتروني' : 'Verify Email'),
        ),
        actions: [
          IconButton(onPressed: widget.onCycleTheme, icon: Icon(_themeIcon(widget.themeIndex))),
          TextButton(
            onPressed: widget.onToggleLang,
            child: Text(ar ? 'EN' : 'AR', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Center(child: NadeemLogoMark(size: 76)),
            const SizedBox(height: 16),
            if (_mode == 0) ...[
              TextField(
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.person_outline),
                  labelText: ar ? 'اسم المستخدم أو البريد الإلكتروني' : 'Username or Email',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                obscureText: true,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.lock_outline),
                  labelText: ar ? 'كلمة المرور' : 'Password',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: NadeemColors.primary,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: widget.onDone,
                child: Text(ar ? 'تسجيل الدخول' : 'Sign In'),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: widget.onDone,
                      icon: const Icon(Icons.g_mobiledata, size: 26),
                      label: const Text('Google'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: widget.onDone,
                      icon: const Icon(Icons.facebook),
                      label: const Text('Facebook'),
                    ),
                  ),
                ],
              ),
              TextButton(
                onPressed: () => setState(() => _mode = 1),
                child: Text(ar ? 'ليس لديك حساب؟ إنشاء حساب جديد' : 'New here? Create account'),
              ),
            ] else if (_mode == 1) ...[
              for (final label in [
                ar ? 'الاسم الأول' : 'First Name',
                ar ? 'الكنية / اسم العائلة' : 'Last Name',
                ar ? 'اسم المستخدم' : 'Username',
                ar ? 'البريد الإلكتروني' : 'Email',
                ar ? 'كلمة المرور' : 'Password',
                ar ? 'تأكيد كلمة المرور' : 'Confirm Password',
                ar ? 'تاريخ الميلاد' : 'Birth Date',
              ]) ...[
                TextField(
                  obscureText: label.contains('مرور') || label.contains('Password'),
                  decoration: InputDecoration(
                    labelText: label,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(height: 10),
              ],
              Row(
                children: [
                  Expanded(
                    child: RadioListTile<String>(
                      value: 'male',
                      groupValue: _gender,
                      onChanged: (v) => setState(() => _gender = v ?? 'male'),
                      title: Text(ar ? 'ذكر' : 'Male'),
                    ),
                  ),
                  Expanded(
                    child: RadioListTile<String>(
                      value: 'female',
                      groupValue: _gender,
                      onChanged: (v) => setState(() => _gender = v ?? 'female'),
                      title: Text(ar ? 'أنثى' : 'Female'),
                    ),
                  ),
                ],
              ),
              CheckboxListTile(
                value: _agreeTerms,
                onChanged: (v) => setState(() => _agreeTerms = v ?? true),
                title: Text(ar ? 'أوافق على شروط الاستخدام وسياسة الخصوصية' : 'I agree to Terms & Privacy'),
              ),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: NadeemColors.primary,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () => setState(() => _mode = 2),
                child: Text(ar ? 'إنشاء الحساب' : 'Create Account'),
              ),
              TextButton(
                onPressed: () => setState(() => _mode = 0),
                child: Text(ar ? 'لديك حساب بالفعل؟ تسجيل الدخول' : 'Already have an account? Sign in'),
              ),
            ] else ...[
              Text(
                ar ? 'أدخل الرمز المكون من 6 خانات المرسل إلى بريدك' : 'Enter the 6-digit code sent to your email',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(
                  6,
                  (i) => SizedBox(
                    width: 46,
                    child: TextField(
                      controller: _otpCtrls[i],
                      textAlign: TextAlign.center,
                      maxLength: 1,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(counterText: '', border: OutlineInputBorder()),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: NadeemColors.primary,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: widget.onDone,
                child: Text(ar ? 'تأكيد الرمز' : 'Verify Code'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class NadeemMainShell extends StatefulWidget {
  final bool isArabic;
  final int themeIndex;
  final SharedPreferences prefs;
  final ValueChanged<bool> onLanguageChanged;
  final ValueChanged<int> onThemeChanged;
  final VoidCallback onCycleTheme;
  final VoidCallback onLogout;

  const NadeemMainShell({
    super.key,
    required this.isArabic,
    required this.themeIndex,
    required this.prefs,
    required this.onLanguageChanged,
    required this.onThemeChanged,
    required this.onCycleTheme,
    required this.onLogout,
  });

  @override
  State<NadeemMainShell> createState() => _NadeemMainShellState();
}

class _NadeemMainShellState extends State<NadeemMainShell> {
  int _tab = 0;

  void _openCreatePostSheet() {
    final ctrl = TextEditingController();
    final ar = widget.isArabic;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 16,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(ar ? 'منشور جديد في نديم' : 'New NADEEM Post', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            TextField(
              controller: ctrl,
              maxLines: 4,
              decoration: InputDecoration(
                hintText: ar ? 'ما الذي يدور في ذهنك؟' : 'What is on your mind?',
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: NadeemColors.primary),
              onPressed: () => Navigator.pop(ctx),
              child: Text(ar ? 'نشر' : 'Publish'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ar = widget.isArabic;
    final pages = [
      _HomeFeedTab(isArabic: ar),
      _GroupsTab(isArabic: ar),
      _MessagesTab(isArabic: ar),
      _ProfileAndSettingsTab(
        isArabic: ar,
        themeIndex: widget.themeIndex,
        prefs: widget.prefs,
        onLanguageChanged: widget.onLanguageChanged,
        onThemeChanged: widget.onThemeChanged,
        onLogout: widget.onLogout,
      ),
    ];

    final pageIndex = _tab > 2 ? _tab - 1 : _tab;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: NadeemColors.primary,
        foregroundColor: Colors.white,
        leading: const Padding(
          padding: EdgeInsets.all(8),
          child: NadeemLogoMark(size: 36, glassFrame: false),
        ),
        title: const Text('NADEEM', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            onPressed: widget.onCycleTheme,
            icon: Icon(_themeIcon(widget.themeIndex)),
            tooltip: ar ? 'تبديل الوضع الفاتح/الداكن' : 'Toggle theme',
          ),
          IconButton(
            icon: const Icon(Icons.notifications_none_rounded),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => _SubSettingsScreen(
                  title: ar ? 'الإشعارات' : 'Notifications',
                  mode: 2,
                  prefs: widget.prefs,
                  isArabic: ar,
                ),
              ),
            ),
          ),
        ],
      ),
      body: pages[pageIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) {
          if (i == 2) {
            _openCreatePostSheet();
            return;
          }
          setState(() => _tab = i);
        },
        destinations: [
          NavigationDestination(icon: const Icon(Icons.home_outlined), selectedIcon: const Icon(Icons.home), label: ar ? 'الرئيسية' : 'Home'),
          NavigationDestination(icon: const Icon(Icons.groups_outlined), selectedIcon: const Icon(Icons.groups), label: ar ? 'المجموعات' : 'Groups'),
          NavigationDestination(
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: const BoxDecoration(color: NadeemColors.primary, shape: BoxShape.circle),
              child: const Icon(Icons.add, color: Colors.white, size: 22),
            ),
            label: ar ? 'نشر' : 'Post',
          ),
          NavigationDestination(icon: const Icon(Icons.chat_bubble_outline), selectedIcon: const Icon(Icons.chat_bubble), label: ar ? 'المحادثات' : 'Chats'),
          NavigationDestination(icon: const Icon(Icons.person_outline), selectedIcon: const Icon(Icons.person), label: ar ? 'الملف' : 'Profile'),
        ],
      ),
    );
  }
}

class _HomeFeedTab extends StatelessWidget {
  final bool isArabic;
  const _HomeFeedTab({required this.isArabic});

  @override
  Widget build(BuildContext context) {
    final stories = ['إضافة', 'أحمد', 'سارة', 'علي', 'مريم'];
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        SizedBox(
          height: 92,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: stories.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, i) => Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(2.5),
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(colors: [NadeemColors.glow, NadeemColors.primary]),
                  ),
                  child: CircleAvatar(
                    radius: 28,
                    backgroundColor: i == 0 ? NadeemColors.deep : NadeemColors.sky,
                    child: Icon(i == 0 ? Icons.add : Icons.person, color: Colors.white),
                  ),
                ),
                const SizedBox(height: 4),
                Text(stories[i], style: const TextStyle(fontSize: 12)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const CircleAvatar(backgroundColor: NadeemColors.primary, child: Icon(Icons.person, color: Colors.white)),
                    const SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(isArabic ? 'أحمد محمد' : 'Ahmed Mohammed', style: const TextStyle(fontWeight: FontWeight.bold)),
                        Text(isArabic ? 'منذ ساعتين' : '2h ago', style: Theme.of(context).textTheme.bodySmall),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(isArabic ? 'صباح الخير مع أصدقاء نديم — واجهة متجاوبة مع الوضع الفاتح والداكن.' : 'Good morning with NADEEM friends.'),
                const SizedBox(height: 10),
                Container(
                  height: 165,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    gradient: const LinearGradient(colors: [NadeemColors.deep, NadeemColors.primary, NadeemColors.glow]),
                  ),
                  child: const Center(child: NadeemLogoMark(size: 72)),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _GroupsTab extends StatelessWidget {
  final bool isArabic;
  const _GroupsTab({required this.isArabic});

  @override
  Widget build(BuildContext context) {
    final items = isArabic
        ? ['عشاق التقنية • 98K عضو', 'محبو السفر • 125K عضو', 'الصور والفنون • 76K عضو']
        : ['Tech Lovers • 98K', 'Travel Fans • 125K', 'Photo & Art • 76K'];
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: items.length,
      itemBuilder: (_, i) => Card(
        child: ListTile(
          leading: const CircleAvatar(backgroundColor: NadeemColors.primary, child: Icon(Icons.groups, color: Colors.white)),
          title: Text(items[i]),
          trailing: FilledButton.tonal(onPressed: () {}, child: Text(isArabic ? 'انضمام' : 'Join')),
        ),
      ),
    );
  }
}

class _MessagesTab extends StatelessWidget {
  final bool isArabic;
  const _MessagesTab({required this.isArabic});

  @override
  Widget build(BuildContext context) {
    final chats = [
      ('سارة أحمد', isArabic ? 'أهلاً! كيف حالك؟' : 'Hi! How are you?'),
      ('مريم خالد', isArabic ? 'شكراً لك' : 'Thanks!'),
    ];
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: chats.length,
      itemBuilder: (_, i) => Card(
        child: ListTile(
          leading: const CircleAvatar(backgroundColor: NadeemColors.deep, child: Icon(Icons.person, color: Colors.white)),
          title: Text(chats[i].$1),
          subtitle: Text(chats[i].$2),
        ),
      ),
    );
  }
}

class _ProfileAndSettingsTab extends StatelessWidget {
  final bool isArabic;
  final int themeIndex;
  final SharedPreferences prefs;
  final ValueChanged<bool> onLanguageChanged;
  final ValueChanged<int> onThemeChanged;
  final VoidCallback onLogout;

  const _ProfileAndSettingsTab({
    required this.isArabic,
    required this.themeIndex,
    required this.prefs,
    required this.onLanguageChanged,
    required this.onThemeChanged,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    final ar = isArabic;
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                const CircleAvatar(radius: 36, backgroundColor: NadeemColors.primary, child: Icon(Icons.person, size: 36, color: Colors.white)),
                const SizedBox(height: 8),
                Text(ar ? 'سارة أحمد' : 'Sara Ahmed', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const Text('@sara_ahmed'),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _StatBox(label: ar ? 'المنشورات' : 'Posts', value: '487'),
                    _StatBox(label: ar ? 'المتابعون' : 'Followers', value: '1.2K'),
                    _StatBox(label: ar ? 'متابَع' : 'Following', value: '267'),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(ar ? 'المظهر واللغة' : 'Theme & Language', style: const TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                SegmentedButton<int>(
                  segments: [
                    ButtonSegment(value: 0, label: Text(ar ? 'تلقائي' : 'Auto')),
                    ButtonSegment(value: 1, label: Text(ar ? 'فاتح' : 'Light')),
                    ButtonSegment(value: 2, label: Text(ar ? 'داكن' : 'Dark')),
                  ],
                  selected: {themeIndex},
                  onSelectionChanged: (s) => onThemeChanged(s.first),
                ),
                SwitchListTile(
                  value: ar,
                  onChanged: onLanguageChanged,
                  title: Text(ar ? 'اللغة العربية (RTL)' : 'Arabic (RTL)'),
                ),
              ],
            ),
          ),
        ),
        Card(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.shield_outlined, color: NadeemColors.primary),
                title: Text(ar ? 'الخصوصية' : 'Privacy'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => _SubSettingsScreen(title: ar ? 'الخصوصية' : 'Privacy', mode: 0, prefs: prefs, isArabic: ar),
                  ),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.lock_outline, color: NadeemColors.primary),
                title: Text(ar ? 'الأمان' : 'Security'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => _SubSettingsScreen(title: ar ? 'الأمان' : 'Security', mode: 1, prefs: prefs, isArabic: ar),
                  ),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.logout, color: Colors.red),
                title: Text(ar ? 'تسجيل الخروج' : 'Sign Out'),
                onTap: onLogout,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatBox extends StatelessWidget {
  final String label;
  final String value;
  const _StatBox({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}

class _SubSettingsScreen extends StatefulWidget {
  final String title;
  final int mode; // 0: privacy, 1: security, 2: notifications
  final SharedPreferences prefs;
  final bool isArabic;

  const _SubSettingsScreen({
    required this.title,
    required this.mode,
    required this.prefs,
    required this.isArabic,
  });

  @override
  State<_SubSettingsScreen> createState() => _SubSettingsScreenState();
}

class _SubSettingsScreenState extends State<_SubSettingsScreen> {
  late bool _a;
  late bool _b;

  @override
  void initState() {
    super.initState();
    _a = widget.prefs.getBool('nadeem_sub_a_${widget.mode}') ?? true;
    _b = widget.prefs.getBool('nadeem_sub_b_${widget.mode}') ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final ar = widget.isArabic;
    final labels = widget.mode == 0
        ? [ar ? 'إظهار حالة الاتصال' : 'Online status', ar ? 'إيصالات قراءة الرسائل' : 'Read receipts']
        : widget.mode == 1
            ? [ar ? 'المصادقة الثنائية' : 'Two-factor auth', ar ? 'تنبيهات تسجيل الدخول' : 'Login alerts']
            : [ar ? 'إشعارات المنشورات' : 'Post alerts', ar ? 'إشعارات الرسائل' : 'Message alerts'];

    return Scaffold(
      appBar: AppBar(backgroundColor: NadeemColors.primary, foregroundColor: Colors.white, title: Text(widget.title)),
      body: ListView(
        children: [
          SwitchListTile(
            value: _a,
            title: Text(labels[0]),
            onChanged: (v) async {
              setState(() => _a = v);
              await widget.prefs.setBool('nadeem_sub_a_${widget.mode}', v);
            },
          ),
          SwitchListTile(
            value: _b,
            title: Text(labels[1]),
            onChanged: (v) async {
              setState(() => _b = v);
              await widget.prefs.setBool('nadeem_sub_b_${widget.mode}', v);
            },
          ),
        ],
      ),
    );
  }
}
