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
  static const primary = Color(0xFF009CA6);
  static const deep = Color(0xFF005B66);
  static const glow = Color(0xFF23DCE6);
  static const sky = Color(0xFF72F2F7);
  static const lightBg = Color(0xFFEDFBFB);
  static const darkBg = Color(0xFF061317);
  static const darkSurface = Color(0xFF0D2228);
  static const accentBlue = Color(0xFF24C6FF);
  static const accentPurple = Color(0xFFC55CFF);
  static const accentAmber = Color(0xFFFFB41F);
}

LinearGradient nadeemGlossGradient({bool isDark = false}) {
  return LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: isDark
        ? const [Color(0xFF136873), NadeemColors.deep, Color(0xFF072127)]
        : const [NadeemColors.sky, NadeemColors.glow, NadeemColors.primary, NadeemColors.deep],
  );
}

class GlossSurface extends StatelessWidget {
  final Widget child;
  final double? height;
  final BorderRadius? borderRadius;

  const GlossSurface({
    super.key,
    required this.child,
    this.height,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ClipRRect(
      borderRadius: borderRadius ?? BorderRadius.zero,
      child: Container(
        width: double.infinity,
        height: height,
        decoration: BoxDecoration(gradient: nadeemGlossGradient(isDark: isDark)),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Positioned(
              top: -42,
              left: -28,
              right: -28,
              height: 115,
              child: Transform.rotate(
                angle: -0.07,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.white.withOpacity(isDark ? 0.14 : 0.34),
                        Colors.white.withOpacity(0.0),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            child,
          ],
        ),
      ),
    );
  }
}

class NadeemLogoMark extends StatelessWidget {
  final double size;
  final bool glassFrame;

  const NadeemLogoMark({super.key, this.size = 92, this.glassFrame = true});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: glassFrame
          ? BoxDecoration(
              borderRadius: BorderRadius.circular(size * 0.25),
              gradient: nadeemGlossGradient(),
              border: Border.all(color: Colors.white.withOpacity(0.88), width: 2.2),
              boxShadow: [
                BoxShadow(
                  color: NadeemColors.glow.withOpacity(0.55),
                  blurRadius: 20,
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

    final pLeft = Paint()..color = NadeemColors.accentBlue;
    final pMid = Paint()..color = NadeemColors.accentPurple;
    final pRight = Paint()..color = NadeemColors.accentAmber;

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

    // Lower cyan-purple arc
    final lowerArc = Path()
      ..moveTo(w * 0.14, h * 0.76)
      ..quadraticBezierTo(w * 0.34, h * 0.94, w * 0.56, h * 0.74)
      ..quadraticBezierTo(w * 0.36, h * 0.86, w * 0.14, h * 0.76)
      ..close();
    canvas.drawPath(lowerArc, Paint()..color = NadeemColors.accentBlue.withOpacity(0.9));

    // Upper amber-purple arc
    final upperArc = Path()
      ..moveTo(w * 0.76, h * 0.34)
      ..quadraticBezierTo(w * 0.95, h * 0.48, w * 0.72, h * 0.64)
      ..quadraticBezierTo(w * 0.87, h * 0.49, w * 0.76, h * 0.34)
      ..close();
    canvas.drawPath(upperArc, Paint()..color = NadeemColors.accentAmber);

    // Sparkle star
    final sx = w * 0.83;
    final sy = h * 0.19;
    final star = Path()
      ..moveTo(sx, sy - w * 0.068)
      ..quadraticBezierTo(sx, sy, sx + w * 0.068, sy)
      ..quadraticBezierTo(sx, sy, sx, sy + w * 0.068)
      ..quadraticBezierTo(sx, sy, sx - w * 0.068, sy)
      ..quadraticBezierTo(sx, sy, sx, sy - w * 0.068);
    canvas.drawPath(star, Paint()..color = const Color(0xFFFFEB80));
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
  int _stage = 0; // 0: welcome, 1: auth, 2: main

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

  void _cycleTheme() => _setTheme((_themeIndex + 1) % 3);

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
      surface: NadeemColors.darkSurface,
      brightness: Brightness.dark,
    );

    Widget home;
    if (_stage == 0) {
      home = WelcomeScreen(
        isArabic: _isArabic,
        themeIndex: _themeIndex,
        onCycleTheme: _cycleTheme,
        onToggleLang: () => _setLanguage(!_isArabic),
        onOpenAuth: (int initialAuthMode) => Navigator.of(context),
        onStartAuth: (mode) {
          setState(() => _stage = 1);
        },
        onSkip: () => setState(() => _stage = 2),
      );
    } else if (_stage == 1) {
      home = AuthScreens(
        isArabic: _isArabic,
        themeIndex: _themeIndex,
        onCycleTheme: _cycleTheme,
        onToggleLang: () => _setLanguage(!_isArabic),
        onBack: () => setState(() => _stage = 0),
        onDone: () => setState(() => _stage = 2),
      );
    } else {
      home = NadeemShell(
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
        dividerTheme: DividerThemeData(
          color: NadeemColors.primary.withOpacity(0.14),
          thickness: 1,
          space: 1,
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: darkScheme,
        scaffoldBackgroundColor: NadeemColors.darkBg,
        dividerTheme: DividerThemeData(
          color: NadeemColors.glow.withOpacity(0.16),
          thickness: 1,
          space: 1,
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

class WelcomeScreen extends StatelessWidget {
  final bool isArabic;
  final int themeIndex;
  final VoidCallback onCycleTheme;
  final VoidCallback onToggleLang;
  final Object Function(int) onOpenAuth;
  final ValueChanged<int> onStartAuth;
  final VoidCallback onSkip;

  const WelcomeScreen({
    super.key,
    required this.isArabic,
    required this.themeIndex,
    required this.onCycleTheme,
    required this.onToggleLang,
    required this.onOpenAuth,
    required this.onStartAuth,
    required this.onSkip,
  });

  @override
  Widget build(BuildContext context) {
    final ar = isArabic;
    return Scaffold(
      body: GlossSurface(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      onPressed: onCycleTheme,
                      icon: Icon(_themeIcon(themeIndex), color: Colors.white),
                    ),
                    TextButton(
                      onPressed: onToggleLang,
                      child: Text(
                        ar ? 'EN' : 'العربية',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                const NadeemLogoMark(size: 112),
                const SizedBox(height: 16),
                const Text(
                  'NADEEM',
                  style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w900, letterSpacing: 1.5),
                ),
                const SizedBox(height: 4),
                Text(
                  ar ? 'تواصل .. أصدقاء .. مجتمع أفضل' : 'Connect .. Friends .. Better Community',
                  style: const TextStyle(color: Colors.white, fontSize: 15),
                ),
                const SizedBox(height: 28),
                // Network orbit graphic matching welcome screen
                SizedBox(
                  height: 170,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withOpacity(0.18),
                          border: Border.all(color: Colors.white.withOpacity(0.55), width: 1.5),
                        ),
                        child: const Icon(Icons.public, size: 68, color: Colors.white),
                      ),
                      for (final pos in [
                        const Alignment(-0.88, -0.55),
                        const Alignment(0.88, -0.55),
                        const Alignment(-0.95, 0.55),
                        const Alignment(0.95, 0.55),
                      ])
                        Align(
                          alignment: pos,
                          child: const CircleAvatar(
                            radius: 20,
                            backgroundColor: Colors.white,
                            child: Icon(Icons.person, color: NadeemColors.primary),
                          ),
                        ),
                    ],
                  ),
                ),
                const Spacer(),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: NadeemColors.deep,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: () => onStartAuth(1),
                    child: Text(ar ? 'إنشاء حساب جديد' : 'Create Account', style: const TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.white),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: () => onStartAuth(0),
                    child: Text(ar ? 'تسجيل الدخول' : 'Sign In', style: const TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
                TextButton(
                  onPressed: onSkip,
                  child: Text(ar ? 'تخطي الآن' : 'Skip now', style: const TextStyle(color: Colors.white)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class AuthScreens extends StatefulWidget {
  final bool isArabic;
  final int themeIndex;
  final VoidCallback onCycleTheme;
  final VoidCallback onToggleLang;
  final VoidCallback onBack;
  final VoidCallback onDone;

  const AuthScreens({
    super.key,
    required this.isArabic,
    required this.themeIndex,
    required this.onCycleTheme,
    required this.onToggleLang,
    required this.onBack,
    required this.onDone,
  });

  @override
  State<AuthScreens> createState() => _AuthScreensState();
}

class _AuthScreensState extends State<AuthScreens> {
  int _mode = 0; // 0: login, 1: register, 2: otp
  bool _rememberMe = true;
  bool _agreeTerms = true;
  String _gender = 'male';
  final List<TextEditingController> _otp = List.generate(6, (_) => TextEditingController());

  @override
  void dispose() {
    for (final c in _otp) {
      c.dispose();
    }
    super.dispose();
  }

  InputDecoration _fieldDeco(String label, IconData icon) {
    return InputDecoration(
      prefixIcon: Icon(icon, color: NadeemColors.primary),
      labelText: label,
      filled: true,
      fillColor: Theme.of(context).colorScheme.surface,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ar = widget.isArabic;
    return Scaffold(
      appBar: AppBar(
        flexibleSpace: const GlossSurface(child: SizedBox.expand()),
        backgroundColor: Colors.transparent,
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
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Center(child: NadeemLogoMark(size: 74)),
          const SizedBox(height: 16),
          if (_mode == 0) ...[
            Center(child: Text(ar ? 'مرحباً بعودتك' : 'Welcome back', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold))),
            const SizedBox(height: 16),
            TextField(decoration: _fieldDeco(ar ? 'البريد الإلكتروني' : 'Email', Icons.email_outlined)),
            const SizedBox(height: 12),
            TextField(obscureText: true, decoration: _fieldDeco(ar ? 'كلمة المرور' : 'Password', Icons.lock_outline)),
            Row(
              children: [
                Checkbox(value: _rememberMe, onChanged: (v) => setState(() => _rememberMe = v ?? true)),
                Text(ar ? 'تذكرني' : 'Remember me'),
                const Spacer(),
                TextButton(onPressed: () {}, child: Text(ar ? 'نسيت كلمة المرور؟' : 'Forgot password?')),
              ],
            ),
            GlossSurface(
              height: 50,
              borderRadius: BorderRadius.circular(12),
              child: TextButton(
                onPressed: widget.onDone,
                child: Text(ar ? 'تسجيل الدخول' : 'Sign In', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(height: 14),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: widget.onDone,
              icon: const Icon(Icons.g_mobiledata, size: 26),
              label: Text(ar ? 'تسجيل الدخول عبر Google' : 'Sign in with Google'),
            ),
            TextButton(
              onPressed: () => setState(() => _mode = 1),
              child: Text(ar ? 'ليس لديك حساب؟ إنشاء حساب جديد' : 'New here? Create account'),
            ),
          ] else if (_mode == 1) ...[
            for (final item in [
              (ar ? 'الاسم' : 'First Name', Icons.person_outline, false),
              (ar ? 'الكنية' : 'Last Name', Icons.badge_outlined, false),
              (ar ? 'اسم المستخدم' : 'Username', Icons.alternate_email, false),
              (ar ? 'البريد الإلكتروني' : 'Email', Icons.email_outlined, false),
              (ar ? 'كلمة المرور' : 'Password', Icons.lock_outline, true),
              (ar ? 'تاريخ الميلاد' : 'Birth Date', Icons.calendar_today_outlined, false),
            ]) ...[
              TextField(obscureText: item.$3, decoration: _fieldDeco(item.$1, item.$2)),
              const SizedBox(height: 10),
            ],
            Row(
              children: [
                Text(ar ? 'الجنس:' : 'Gender:'),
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
            GlossSurface(
              height: 50,
              borderRadius: BorderRadius.circular(12),
              child: TextButton(
                onPressed: () => setState(() => _mode = 2),
                child: Text(ar ? 'إنشاء حساب جديد' : 'Create Account', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
            TextButton(
              onPressed: () => setState(() => _mode = 0),
              child: Text(ar ? 'لديك حساب بالفعل؟ تسجيل الدخول' : 'Already have an account? Sign in'),
            ),
          ] else ...[
            Center(
              child: Text(
                ar ? 'أدخل الرمز المرسل إلى بريدك الإلكتروني' : 'Enter the 6-digit code sent to your email',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 8),
            const Center(child: Text('user@nadeem.app', style: TextStyle(color: NadeemColors.primary))),
            const SizedBox(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(
                6,
                (i) => SizedBox(
                  width: 46,
                  child: TextField(
                    controller: _otp[i],
                    textAlign: TextAlign.center,
                    maxLength: 1,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      counterText: '',
                      filled: true,
                      fillColor: Theme.of(context).colorScheme.surface,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 18),
            GlossSurface(
              height: 50,
              borderRadius: BorderRadius.circular(12),
              child: TextButton(
                onPressed: widget.onDone,
                child: Text(ar ? 'تأكيد الرمز' : 'Verify Code', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class NadeemShell extends StatefulWidget {
  final bool isArabic;
  final int themeIndex;
  final SharedPreferences prefs;
  final ValueChanged<bool> onLanguageChanged;
  final ValueChanged<int> onThemeChanged;
  final VoidCallback onCycleTheme;
  final VoidCallback onLogout;

  const NadeemShell({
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
  State<NadeemShell> createState() => _NadeemShellState();
}

class _NadeemShellState extends State<NadeemShell> {
  int _tab = 0; // 0: home, 1: chats, 2: groups, 3: profile, 4: settings hub

  void _openCreatePost() {
    final ctrl = TextEditingController();
    final ar = widget.isArabic;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(left: 16, right: 16, top: 16, bottom: MediaQuery.of(ctx).viewInsets.bottom + 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(ar ? 'ما الذي يدور في ذهنك؟' : 'What is on your mind?', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            TextField(controller: ctrl, maxLines: 4, decoration: const InputDecoration(border: OutlineInputBorder())),
            const SizedBox(height: 12),
            GlossSurface(
              height: 48,
              borderRadius: BorderRadius.circular(12),
              child: TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text(ar ? 'نشر' : 'Publish', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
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
      _HomeScreen(isArabic: ar, onCreatePost: _openCreatePost),
      _ChatsScreen(isArabic: ar),
      _GroupsScreen(isArabic: ar),
      _ProfileScreen(
        isArabic: ar,
        onOpenSettings: () => setState(() => _tab = 4),
      ),
      _SettingsHubScreen(
        isArabic: ar,
        themeIndex: widget.themeIndex,
        prefs: widget.prefs,
        onLanguageChanged: widget.onLanguageChanged,
        onThemeChanged: widget.onThemeChanged,
        onLogout: widget.onLogout,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        flexibleSpace: const GlossSurface(child: SizedBox.expand()),
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
        leading: const Padding(padding: EdgeInsets.all(8), child: NadeemLogoMark(size: 36, glassFrame: false)),
        title: Text(
          _tab == 0
              ? 'NADEEM'
              : _tab == 1
                  ? (ar ? 'الرسائل' : 'Messages')
                  : _tab == 2
                      ? (ar ? 'المجموعات' : 'Groups')
                      : _tab == 3
                          ? (ar ? 'الملف الشخصي' : 'Profile')
                          : (ar ? 'الإعدادات والخصوصية' : 'Settings & Privacy'),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(onPressed: widget.onCycleTheme, icon: Icon(_themeIcon(widget.themeIndex))),
          IconButton(
            icon: const Icon(Icons.notifications_none_rounded),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => _NotificationsDetailScreen(isArabic: ar, prefs: widget.prefs)),
            ),
          ),
        ],
      ),
      body: pages[_tab],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: [
          NavigationDestination(icon: const Icon(Icons.home_outlined), selectedIcon: const Icon(Icons.home), label: ar ? 'الرئيسية' : 'Home'),
          NavigationDestination(icon: const Icon(Icons.chat_bubble_outline), selectedIcon: const Icon(Icons.chat_bubble), label: ar ? 'الرسائل' : 'Chats'),
          NavigationDestination(icon: const Icon(Icons.groups_outlined), selectedIcon: const Icon(Icons.groups), label: ar ? 'المجموعات' : 'Groups'),
          NavigationDestination(icon: const Icon(Icons.person_outline), selectedIcon: const Icon(Icons.person), label: ar ? 'الملف' : 'Profile'),
          NavigationDestination(icon: const Icon(Icons.settings_outlined), selectedIcon: const Icon(Icons.settings), label: ar ? 'المزيد' : 'More'),
        ],
      ),
    );
  }
}

class _HomeScreen extends StatelessWidget {
  final bool isArabic;
  final VoidCallback onCreatePost;
  const _HomeScreen({required this.isArabic, required this.onCreatePost});

  @override
  Widget build(BuildContext context) {
    final ar = isArabic;
    final stories = [
      (ar ? 'إضافة' : 'Add', Icons.add),
      (ar ? 'رحلات' : 'Trips', Icons.landscape),
      (ar ? 'أصدقاء' : 'Friends', Icons.people),
      (ar ? 'طبيعة' : 'Nature', Icons.park),
    ];

    return ListView(
      children: [
        SizedBox(
          height: 102,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            scrollDirection: Axis.horizontal,
            itemCount: stories.length,
            separatorBuilder: (_, __) => const SizedBox(width: 14),
            itemBuilder: (_, i) => Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(2.5),
                  decoration: BoxDecoration(shape: BoxShape.circle, gradient: nadeemGlossGradient()),
                  child: CircleAvatar(radius: 27, backgroundColor: NadeemColors.primary, child: Icon(stories[i].$2, color: Colors.white)),
                ),
                const SizedBox(height: 4),
                Text(stories[i].$1, style: const TextStyle(fontSize: 12)),
              ],
            ),
          ),
        ),
        const Divider(),
        ListTile(
          leading: const CircleAvatar(backgroundColor: NadeemColors.primary, child: Icon(Icons.person, color: Colors.white)),
          title: Text(ar ? 'ما الذي يدور في ذهنك؟' : 'What is on your mind?'),
          onTap: onCreatePost,
        ),
        const Divider(),
        ListTile(
          leading: const CircleAvatar(backgroundColor: NadeemColors.deep, child: Icon(Icons.person, color: Colors.white)),
          title: Text(ar ? 'سارة أحمد' : 'Sara Ahmed', style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Text(ar ? 'منذ ساعة • يوم رائع في الطبيعة' : '1h ago • Great day in nature'),
        ),
        GlossSurface(
          height: 215,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const NadeemLogoMark(size: 74),
                const SizedBox(height: 8),
                Text(ar ? 'يوم رائع في الطبيعة' : 'Great day in nature', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            children: [
              const Icon(Icons.favorite, color: Colors.red, size: 20),
              const SizedBox(width: 4),
              const Text('128'),
              const SizedBox(width: 18),
              const Icon(Icons.chat_bubble_outline, size: 20),
              const SizedBox(width: 4),
              const Text('24'),
              const Spacer(),
              const Icon(Icons.share_outlined, size: 20),
              const SizedBox(width: 4),
              Text(ar ? 'مشاركة' : 'Share'),
            ],
          ),
        ),
      ],
    );
  }
}

class _ChatsScreen extends StatelessWidget {
  final bool isArabic;
  const _ChatsScreen({required this.isArabic});

  @override
  Widget build(BuildContext context) {
    final ar = isArabic;
    final items = [
      (ar ? 'أحمد محمد' : 'Ahmed Mohammed', ar ? 'حسناً، نلتقي غداً؟' : 'Okay, meet tomorrow?', '15:24', '3'),
      (ar ? 'مريم خالد' : 'Maryam Khaled', ar ? 'ممتاز، شكراً لك' : 'Great, thanks!', '14:50', '1'),
      (ar ? 'مجموعة الأصدقاء' : 'Friends Group', ar ? 'صورة' : 'Photo', '13:20', ''),
      (ar ? 'علي حسن' : 'Ali Hassan', ar ? 'تمام، سأكون هناك' : 'Sure, I will be there', '12:17', ''),
    ];

    return ListView.separated(
      itemCount: items.length,
      separatorBuilder: (_, __) => const Divider(),
      itemBuilder: (_, i) => ListTile(
        leading: Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(shape: BoxShape.circle, gradient: nadeemGlossGradient()),
          child: const Icon(Icons.person, color: Colors.white),
        ),
        title: Text(items[i].$1, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(items[i].$2),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(items[i].$3, style: const TextStyle(fontSize: 11)),
            if (items[i].$4.isNotEmpty)
              Container(
                margin: const EdgeInsets.only(top: 4),
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: const BoxDecoration(color: NadeemColors.primary, shape: BoxShape.circle),
                child: Text(items[i].$4, style: const TextStyle(color: Colors.white, fontSize: 11)),
              ),
          ],
        ),
      ),
    );
  }
}

class _GroupsScreen extends StatelessWidget {
  final bool isArabic;
  const _GroupsScreen({required this.isArabic});

  @override
  Widget build(BuildContext context) {
    final ar = isArabic;
    final groups = [
      (ar ? 'محبو السفر' : 'Travel Lovers', '125K', Icons.flight_takeoff),
      (ar ? 'التقنية والبرمجة' : 'Tech & Code', '98K', Icons.code),
      (ar ? 'الصور والفنون' : 'Photo & Art', '76K', Icons.palette),
      (ar ? 'الرياضة والصحة' : 'Sports & Health', '180K', Icons.fitness_center),
    ];

    return ListView.separated(
      itemCount: groups.length,
      separatorBuilder: (_, __) => const Divider(),
      itemBuilder: (_, i) => ListTile(
        leading: GlossSurface(
          height: 48,
          borderRadius: BorderRadius.circular(12),
          child: SizedBox(width: 48, child: Icon(groups[i].$3, color: Colors.white)),
        ),
        title: Text(groups[i].$1, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text('${groups[i].$2} ${ar ? 'عضو' : 'members'}'),
        trailing: OutlinedButton(onPressed: () {}, child: Text(ar ? 'انضمام' : 'Join')),
      ),
    );
  }
}

class _ProfileScreen extends StatefulWidget {
  final bool isArabic;
  final VoidCallback onOpenSettings;
  const _ProfileScreen({required this.isArabic, required this.onOpenSettings});

  @override
  State<_ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<_ProfileScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final ar = widget.isArabic;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ListView(
      children: [
        Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.bottomCenter,
          children: [
            const GlossSurface(height: 150, child: SizedBox.expand()),
            Positioned(
              bottom: -44,
              child: Container(
                padding: const EdgeInsets.all(3.5),
                decoration: BoxDecoration(shape: BoxShape.circle, gradient: nadeemGlossGradient()),
                child: CircleAvatar(
                  radius: 44,
                  backgroundColor: isDark ? NadeemColors.darkBg : Colors.white,
                  child: const Icon(Icons.person, size: 44, color: NadeemColors.primary),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 50),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(ar ? 'سارة أحمد' : 'Sara Ahmed', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(width: 6),
            const Icon(Icons.verified, color: NadeemColors.primary, size: 19),
          ],
        ),
        const Center(child: Text('@sara_ahmed', style: TextStyle(color: Colors.grey))),
        const SizedBox(height: 14),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _Stat(label: ar ? 'المنشورات' : 'Posts', val: '487'),
            _Stat(label: ar ? 'المتابعون' : 'Followers', val: '1.2K'),
            _Stat(label: ar ? 'متابَع' : 'Following', val: '267'),
          ],
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {},
                  child: Text(ar ? 'تعديل الملف الشخصي' : 'Edit Profile'),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                style: IconButton.styleFrom(backgroundColor: NadeemColors.primary),
                onPressed: widget.onOpenSettings,
                icon: const Icon(Icons.settings, color: Colors.white),
              ),
            ],
          ),
        ),
        Row(
          children: [
            for (final e in [
              (0, ar ? 'المنشورات' : 'Posts'),
              (1, ar ? 'الصور' : 'Photos'),
              (2, ar ? 'المجموعات' : 'Groups'),
            ])
              Expanded(
                child: InkWell(
                  onTap: () => setState(() => _tab = e.$1),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(color: _tab == e.$1 ? NadeemColors.primary : Colors.transparent, width: 2.5),
                      ),
                    ),
                    child: Text(e.$2, textAlign: TextAlign.center, style: TextStyle(fontWeight: _tab == e.$1 ? FontWeight.bold : FontWeight.normal)),
                  ),
                ),
              ),
          ],
        ),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.all(6),
          itemCount: 3,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, crossAxisSpacing: 6, mainAxisSpacing: 6),
          itemBuilder: (_, i) => GlossSurface(
            borderRadius: BorderRadius.circular(8),
            child: Center(
              child: Icon(_tab == 0 ? Icons.article_outlined : _tab == 1 ? Icons.photo : Icons.groups, color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final String val;
  const _Stat({required this.label, required this.val});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(val, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}

class _SettingsHubScreen extends StatefulWidget {
  final bool isArabic;
  final int themeIndex;
  final SharedPreferences prefs;
  final ValueChanged<bool> onLanguageChanged;
  final ValueChanged<int> onThemeChanged;
  final VoidCallback onLogout;

  const _SettingsHubScreen({
    required this.isArabic,
    required this.themeIndex,
    required this.prefs,
    required this.onLanguageChanged,
    required this.onThemeChanged,
    required this.onLogout,
  });

  @override
  State<_SettingsHubScreen> createState() => _SettingsHubScreenState();
}

class _SettingsHubScreenState extends State<_SettingsHubScreen> {
  String _query = '';

  Widget _box({required String title, required IconData icon, required List<Widget> children}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: isDark ? NadeemColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: NadeemColors.primary.withOpacity(0.28)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GlossSurface(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
              child: Row(
                children: [
                  Icon(icon, color: Colors.white, size: 20),
                  const SizedBox(width: 8),
                  Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ),
          ...children,
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ar = widget.isArabic;
    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        GlossSurface(
          height: 128,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.settings, color: Colors.white, size: 38),
                const SizedBox(height: 6),
                Text(ar ? 'الإعدادات والخصوصية' : 'Settings & Privacy', style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(12),
          child: TextField(
            onChanged: (v) => setState(() => _query = v.trim()),
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search),
              hintText: ar ? 'ابحث في الإعدادات...' : 'Search settings...',
              filled: true,
              fillColor: Theme.of(context).colorScheme.surface,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(24)),
            ),
          ),
        ),
        // صندوق الإعدادات
        _box(
          title: ar ? 'الإعدادات' : 'Settings',
          icon: Icons.tune,
          children: [
            ListTile(
              leading: const Icon(Icons.account_circle_outlined, color: NadeemColors.primary),
              title: Text(ar ? 'مركز الحساب' : 'Account Center'),
              subtitle: Text(ar ? 'معلوماتك الشخصية وأمان حسابك' : 'Personal info & account'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => _AccountCenterScreen(isArabic: ar))),
            ),
            const Divider(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: SegmentedButton<int>(
                segments: [
                  ButtonSegment(value: 0, label: Text(ar ? 'تلقائي' : 'Auto')),
                  ButtonSegment(value: 1, label: Text(ar ? 'فاتح' : 'Light')),
                  ButtonSegment(value: 2, label: Text(ar ? 'داكن' : 'Dark')),
                ],
                selected: {widget.themeIndex},
                onSelectionChanged: (s) => widget.onThemeChanged(s.first),
              ),
            ),
            SwitchListTile(
              value: ar,
              onChanged: widget.onLanguageChanged,
              title: Text(ar ? 'اللغة العربية (RTL)' : 'Arabic (RTL)'),
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.notifications_none, color: NadeemColors.primary),
              title: Text(ar ? 'الإشعارات' : 'Notifications'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => _NotificationsDetailScreen(isArabic: ar, prefs: widget.prefs))),
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: Text(ar ? 'تسجيل الخروج' : 'Sign Out', style: const TextStyle(color: Colors.red)),
              onTap: widget.onLogout,
            ),
          ],
        ),
        // صندوق الخصوصية
        _box(
          title: ar ? 'الخصوصية' : 'Privacy',
          icon: Icons.shield_outlined,
          children: [
            _PrefSwitch(prefs: widget.prefs, k: 'priv_posts', label: ar ? 'من يمكنه رؤية منشوراتك؟ (الأصدقاء فقط)' : 'Posts visibility (Friends)', def: true),
            const Divider(),
            _PrefSwitch(prefs: widget.prefs, k: 'priv_online', label: ar ? 'إظهار حالة الاتصال' : 'Online status', def: true),
            const Divider(),
            _PrefSwitch(prefs: widget.prefs, k: 'priv_read', label: ar ? 'إيصالات قراءة الرسائل' : 'Read receipts', def: true),
          ],
        ),
        // صندوق الأمان
        _box(
          title: ar ? 'الأمان' : 'Security',
          icon: Icons.lock_outline,
          children: [
            _PrefSwitch(prefs: widget.prefs, k: 'sec_2fa', label: ar ? 'المصادقة الثنائية' : 'Two-factor auth', def: true),
            const Divider(),
            _PrefSwitch(prefs: widget.prefs, k: 'sec_alerts', label: ar ? 'تنبيهات تسجيل الدخول' : 'Login alerts', def: true),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.verified_user_outlined, color: NadeemColors.primary),
              title: Text(ar ? 'مركز الخصوصية والأمان' : 'Privacy & Security Center'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => _SecurityCenterScreen(isArabic: ar))),
            ),
          ],
        ),
        if (_query.isNotEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(ar ? 'بحث نشط: $_query' : 'Filter: $_query', style: const TextStyle(color: Colors.grey)),
          ),
      ],
    );
  }
}

class _PrefSwitch extends StatefulWidget {
  final SharedPreferences prefs;
  final String k;
  final String label;
  final bool def;
  const _PrefSwitch({required this.prefs, required this.k, required this.label, required this.def});

  @override
  State<_PrefSwitch> createState() => _PrefSwitchState();
}

class _PrefSwitchState extends State<_PrefSwitch> {
  late bool _val;

  @override
  void initState() {
    super.initState();
    _val = widget.prefs.getBool('nadeem_${widget.k}') ?? widget.def;
  }

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      activeColor: NadeemColors.primary,
      value: _val,
      title: Text(widget.label),
      onChanged: (v) async {
        setState(() => _val = v);
        await widget.prefs.setBool('nadeem_${widget.k}', v);
      },
    );
  }
}

class _AccountCenterScreen extends StatelessWidget {
  final bool isArabic;
  const _AccountCenterScreen({required this.isArabic});

  @override
  Widget build(BuildContext context) {
    final ar = isArabic;
    return Scaffold(
      appBar: AppBar(
        flexibleSpace: const GlossSurface(child: SizedBox.expand()),
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        title: Text(ar ? 'مركز الحساب' : 'Account Center'),
      ),
      body: ListView(
        children: [
          ListTile(
            leading: const CircleAvatar(backgroundColor: NadeemColors.primary, child: Icon(Icons.person, color: Colors.white)),
            title: Text(ar ? 'أحمد محمد' : 'Ahmed Mohammed', style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: const Text('@ahmednadeem'),
          ),
          const Divider(),
          ListTile(title: Text(ar ? 'البريد الإلكتروني' : 'Email'), subtitle: const Text('ahmed@example.com')),
          ListTile(title: Text(ar ? 'رقم الهاتف' : 'Phone'), subtitle: const Text('+966 50 123 4567')),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: GlossSurface(
              height: 48,
              borderRadius: BorderRadius.circular(12),
              child: TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(ar ? 'حفظ التغييرات' : 'Save Changes', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NotificationsDetailScreen extends StatelessWidget {
  final bool isArabic;
  final SharedPreferences prefs;
  const _NotificationsDetailScreen({required this.isArabic, required this.prefs});

  @override
  Widget build(BuildContext context) {
    final ar = isArabic;
    return Scaffold(
      appBar: AppBar(
        flexibleSpace: const GlossSurface(child: SizedBox.expand()),
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        title: Text(ar ? 'الإشعارات' : 'Notifications'),
      ),
      body: ListView(
        children: [
          _PrefSwitch(prefs: prefs, k: 'n_posts', label: ar ? 'إشعارات المنشورات' : 'Post notifications', def: true),
          const Divider(),
          _PrefSwitch(prefs: prefs, k: 'n_msgs', label: ar ? 'إشعارات الرسائل' : 'Message notifications', def: true),
          const Divider(),
          _PrefSwitch(prefs: prefs, k: 'n_friends', label: ar ? 'إشعارات الأصدقاء' : 'Friend notifications', def: true),
          const Divider(),
          _PrefSwitch(prefs: prefs, k: 'n_groups', label: ar ? 'إشعارات المجموعات' : 'Group notifications', def: true),
        ],
      ),
    );
  }
}

class _SecurityCenterScreen extends StatelessWidget {
  final bool isArabic;
  const _SecurityCenterScreen({required this.isArabic});

  @override
  Widget build(BuildContext context) {
    final ar = isArabic;
    return Scaffold(
      appBar: AppBar(
        flexibleSpace: const GlossSurface(child: SizedBox.expand()),
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        title: Text(ar ? 'مركز الخصوصية والأمان' : 'Privacy & Security Center'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          GlossSurface(
            height: 110,
            borderRadius: BorderRadius.circular(14),
            child: Center(
              child: Text(
                ar ? 'حسابك آمن • جميع إعدادات الأمان مفعّلة' : 'Your account is protected',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ),
          ),
          const SizedBox(height: 14),
          ListTile(title: Text(ar ? 'نشاط الحساب' : 'Account Activity'), subtitle: Text(ar ? 'مراجعة نشاطك' : 'Review activity')),
          const Divider(),
          ListTile(title: Text(ar ? 'البيانات والخصوصية' : 'Data & Privacy'), subtitle: Text(ar ? 'إدارة بياناتك الشخصية' : 'Manage data')),
          const Divider(),
          ListTile(title: Text(ar ? 'الحظر والتقييد' : 'Blocking'), subtitle: Text(ar ? 'إدارة المستخدمين المحظورين' : 'Blocked users')),
        ],
      ),
    );
  }
}
