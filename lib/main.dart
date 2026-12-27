import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
      final themeIndex = prefs.getInt('nadeem_theme_mode') ?? 1;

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
        : const [
            NadeemColors.sky,
            NadeemColors.glow,
            NadeemColors.primary,
            NadeemColors.deep,
          ],
  );
}

class NadeemTheme {
  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: NadeemColors.primary,
      primary: NadeemColors.primary,
      secondary: NadeemColors.glow,
      surface: Colors.white,
      brightness: Brightness.light,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: NadeemColors.lightBg,
      dividerTheme: DividerThemeData(
        color: NadeemColors.primary.withOpacity(0.14),
        thickness: 1,
        space: 1,
      ),
    );
  }

  static ThemeData dark() {
    final scheme = ColorScheme.fromSeed(
      seedColor: NadeemColors.glow,
      primary: NadeemColors.glow,
      secondary: NadeemColors.sky,
      surface: NadeemColors.darkSurface,
      brightness: Brightness.dark,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: NadeemColors.darkBg,
      dividerTheme: DividerThemeData(
        color: NadeemColors.glow.withOpacity(0.16),
        thickness: 1,
        space: 1,
      ),
    );
  }
}

class GlossSurface extends StatelessWidget {
  final Widget child;
  final double? width;
  final double? height;
  final BorderRadius? borderRadius;

  const GlossSurface({
    super.key,
    required this.child,
    this.width,
    this.height,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ClipRRect(
      borderRadius: borderRadius ?? BorderRadius.zero,
      child: SizedBox(
        width: width ?? double.infinity,
        height: height,
        child: DecoratedBox(
          decoration: BoxDecoration(gradient: nadeemGlossGradient(isDark: isDark)),
          child: Stack(
            fit: StackFit.passthrough,
            children: [
              Positioned(
                top: -38,
                left: -24,
                right: -24,
                height: 95,
                child: IgnorePointer(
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
              ),
              child,
            ],
          ),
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

class PostItem {
  final String id;
  final String author;
  final String timeLabel;
  final String text;
  final String mediaType;
  final double aspectRatio;
  int likes;
  int shares;
  bool liked;
  bool saved;
  final List<String> comments;

  PostItem({
    required this.id,
    required this.author,
    required this.timeLabel,
    required this.text,
    required this.mediaType,
    required this.aspectRatio,
    required this.likes,
    this.shares = 0,
    required this.liked,
    required this.saved,
    required this.comments,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'author': author,
        'timeLabel': timeLabel,
        'text': text,
        'mediaType': mediaType,
        'aspectRatio': aspectRatio,
        'likes': likes,
        'shares': shares,
        'liked': liked,
        'saved': saved,
        'comments': comments,
      };

  factory PostItem.fromMap(Map<String, dynamic> m) => PostItem(
        id: m['id'] as String,
        author: m['author'] as String,
        timeLabel: m['timeLabel'] as String,
        text: m['text'] as String,
        mediaType: (m['mediaType'] as String?) ?? 'image',
        aspectRatio: ((m['aspectRatio'] as num?) ?? 1.25).toDouble(),
        likes: (m['likes'] as int?) ?? 0,
        shares: (m['shares'] as int?) ?? 0,
        liked: (m['liked'] as bool?) ?? false,
        saved: (m['saved'] as bool?) ?? false,
        comments: List<String>.from((m['comments'] as List?) ?? const []),
      );
}

class ReelItem {
  final String id;
  final String author;
  final String caption;
  final String duration;
  int likes;
  int shares;
  bool liked;
  bool saved;
  final List<String> comments;

  ReelItem({
    required this.id,
    required this.author,
    required this.caption,
    required this.duration,
    required this.likes,
    this.shares = 0,
    required this.liked,
    required this.saved,
    required this.comments,
  });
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
      theme: NadeemTheme.light(),
      darkTheme: NadeemTheme.dark(),
      home: NadeemShell(
        isArabic: _isArabic,
        themeIndex: _themeIndex,
        prefs: widget.prefs,
        onLanguageChanged: _setLanguage,
        onThemeChanged: _setTheme,
        onCycleTheme: _cycleTheme,
      ),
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

class NadeemShell extends StatefulWidget {
  final bool isArabic;
  final int themeIndex;
  final SharedPreferences prefs;
  final ValueChanged<bool> onLanguageChanged;
  final ValueChanged<int> onThemeChanged;
  final VoidCallback onCycleTheme;

  const NadeemShell({
    super.key,
    required this.isArabic,
    required this.themeIndex,
    required this.prefs,
    required this.onLanguageChanged,
    required this.onThemeChanged,
    required this.onCycleTheme,
  });

  @override
  State<NadeemShell> createState() => _NadeemShellState();
}

class _NadeemShellState extends State<NadeemShell> {
  int _tab = 0;
  late List<PostItem> _posts;
  late List<ReelItem> _reels;
  late List<String> _stories;

  @override
  void initState() {
    super.initState();
    _posts = _loadPosts();
    _stories = List<String>.from(
      widget.prefs.getStringList('nadeem_stories_v1') ?? ['رحلات', 'أصدقاء', 'طبيعة'],
    );
    _reels = [
      ReelItem(
        id: 'r1',
        author: 'سارة أحمد',
        caption: 'جولة سريعة في الطبيعة مع أصدقاء نديم',
        duration: '0:18',
        likes: 340,
        shares: widget.prefs.getInt('nadeem_reel_shares_r1') ?? 12,
        liked: false,
        saved: widget.prefs.getBool('nadeem_reel_saved_r1') ?? false,
        comments: ['جميل جداً!', 'مكان رائع'],
      ),
      ReelItem(
        id: 'r2',
        author: 'أحمد محمد',
        caption: 'فيديو عمودي 9:16',
        duration: '0:24',
        likes: 192,
        shares: widget.prefs.getInt('nadeem_reel_shares_r2') ?? 6,
        liked: false,
        saved: widget.prefs.getBool('nadeem_reel_saved_r2') ?? false,
        comments: ['استمر'],
      ),
    ];
  }

  List<PostItem> _loadPosts() {
    final raw = widget.prefs.getString('nadeem_posts_v2');
    if (raw != null && raw.isNotEmpty) {
      try {
        final list = jsonDecode(raw) as List;
        return list.map((e) => PostItem.fromMap(Map<String, dynamic>.from(e as Map))).toList();
      } catch (_) {}
    }
    return [
      PostItem(
        id: 'p1',
        author: 'سارة أحمد',
        timeLabel: 'منذ ساعة',
        text: 'يوم رائع في الطبيعة',
        mediaType: 'image',
        aspectRatio: 1.25,
        likes: 128,
        shares: 9,
        liked: true,
        saved: false,
        comments: ['لقطة رائعة', 'أحسنت'],
      ),
      PostItem(
        id: 'p2',
        author: 'أحمد محمد',
        timeLabel: 'منذ 3 ساعات',
        text: 'فيديو عمودي 9:16',
        mediaType: 'video',
        aspectRatio: 9 / 16,
        likes: 76,
        shares: 4,
        liked: false,
        saved: false,
        comments: ['واضح وسلس'],
      ),
    ];
  }

  Future<void> _savePosts() async {
    await widget.prefs.setString('nadeem_posts_v2', jsonEncode(_posts.map((e) => e.toMap()).toList()));
  }

  void _openAddStorySheet() {
    final ar = widget.isArabic;
    final ctrl = TextEditingController();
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
            Text(ar ? 'إضافة قصة جديدة' : 'Add Story', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            TextField(
              controller: ctrl,
              decoration: InputDecoration(
                hintText: ar ? 'عنوان القصة...' : 'Story title...',
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            GlossSurface(
              height: 46,
              borderRadius: BorderRadius.circular(12),
              child: TextButton(
                onPressed: () async {
                  final navigator = Navigator.of(ctx);
                  final title = ctrl.text.trim().isEmpty ? (ar ? 'قصة جديدة' : 'New Story') : ctrl.text.trim();
                  setState(() => _stories.insert(0, title));
                  await widget.prefs.setStringList('nadeem_stories_v1', _stories);
                  if (ctx.mounted) navigator.pop();
                },
                child: Text(ar ? 'نشر القصة' : 'Post Story', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openCreatePostSheet() {
    final ar = widget.isArabic;
    final ctrl = TextEditingController();
    String mediaType = 'image';
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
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
              Text(ar ? 'إنشاء منشور' : 'Create Post', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              TextField(
                controller: ctrl,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: ar ? 'ما الذي يدور في ذهنك؟' : 'What is on your mind?',
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              SegmentedButton<String>(
                segments: [
                  ButtonSegment(value: 'image', label: Text(ar ? 'صورة' : 'Photo')),
                  ButtonSegment(value: 'video', label: Text(ar ? 'فيديو 9:16' : 'Video 9:16')),
                ],
                selected: {mediaType},
                onSelectionChanged: (s) => setSheet(() => mediaType = s.first),
              ),
              const SizedBox(height: 12),
              GlossSurface(
                height: 46,
                borderRadius: BorderRadius.circular(12),
                child: TextButton(
                  onPressed: () {
                    final body = ctrl.text.trim().isEmpty ? (ar ? 'منشور جديد' : 'New post') : ctrl.text.trim();
                    setState(() {
                      _posts.insert(
                        0,
                        PostItem(
                          id: 'p_${DateTime.now().millisecondsSinceEpoch}',
                          author: ar ? 'سارة أحمد' : 'Sara Ahmed',
                          timeLabel: ar ? 'الآن' : 'Just now',
                          text: body,
                          mediaType: mediaType,
                          aspectRatio: mediaType == 'video' ? (9 / 16) : 1.25,
                          likes: 0,
                          liked: false,
                          saved: false,
                          comments: [],
                        ),
                      );
                    });
                    _savePosts();
                    Navigator.pop(ctx);
                  },
                  child: Text(ar ? 'نشر' : 'Publish', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openCommentsSheet({required String title, required List<String> comments, required ValueChanged<String> onAdd}) {
    final ctrl = TextEditingController();
    final ar = widget.isArabic;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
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
              Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const Divider(),
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 220),
                child: comments.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(ar ? 'لا توجد تعليقات' : 'No comments', textAlign: TextAlign.center),
                      )
                    : ListView.builder(
                        shrinkWrap: true,
                        itemCount: comments.length,
                        itemBuilder: (_, i) => ListTile(
                          dense: true,
                          leading: const Icon(Icons.chat_bubble_outline, size: 18),
                          title: Text(comments[i]),
                        ),
                      ),
              ),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: ctrl,
                      decoration: InputDecoration(hintText: ar ? 'اكتب تعليقاً...' : 'Write a comment...'),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.send, color: NadeemColors.primary),
                    onPressed: () {
                      final t = ctrl.text.trim();
                      if (t.isEmpty) return;
                      onAdd(t);
                      ctrl.clear();
                      setSheet(() {});
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _shareReel(ReelItem r) async {
    final ar = widget.isArabic;
    final messenger = ScaffoldMessenger.of(context);
    await Clipboard.setData(ClipboardData(text: 'NADEEM Reel • ${r.author}: ${r.caption}'));
    setState(() => r.shares += 1);
    await widget.prefs.setInt('nadeem_reel_shares_${r.id}', r.shares);
    if (!context.mounted) return;
    messenger.showSnackBar(
      SnackBar(content: Text(ar ? 'تم نسخ رابط المشاركة' : 'Share link copied')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ar = widget.isArabic;
    final titles = [
      'NADEEM',
      ar ? 'الريلز' : 'Reels',
      ar ? 'المحادثات' : 'Chats',
      ar ? 'الملف الشخصي' : 'Profile',
      ar ? 'الإعدادات والخصوصية' : 'Settings & Privacy',
    ];

    final pages = [
      _HomeFeedTab(
        isArabic: ar,
        stories: _stories,
        posts: _posts,
        onAddStory: _openAddStorySheet,
        onOpenCreate: _openCreatePostSheet,
        onToggleLike: (p) {
          setState(() {
            p.liked = !p.liked;
            p.likes += p.liked ? 1 : -1;
          });
          _savePosts();
        },
        onToggleSave: (p) {
          setState(() => p.saved = !p.saved);
          _savePosts();
        },
        onShare: (p) async {
          final messenger = ScaffoldMessenger.of(context);
          setState(() => p.shares += 1);
          _savePosts();
          await Clipboard.setData(ClipboardData(text: 'NADEEM • ${p.author}: ${p.text}'));
          if (!context.mounted) return;
          messenger.showSnackBar(
            SnackBar(content: Text(ar ? 'تم نسخ رابط المنشور' : 'Post link copied')),
          );
        },
        onOpenComments: (p) => _openCommentsSheet(
          title: '${ar ? 'تعليقات' : 'Comments'} • ${p.author}',
          comments: p.comments,
          onAdd: (c) {
            setState(() => p.comments.add(c));
            _savePosts();
          },
        ),
      ),
      _ReelsTab(
        reels: _reels,
        onToggleLike: (r) => setState(() {
          r.liked = !r.liked;
          r.likes += r.liked ? 1 : -1;
        }),
        onToggleSave: (r) async {
          setState(() => r.saved = !r.saved);
          await widget.prefs.setBool('nadeem_reel_saved_${r.id}', r.saved);
        },
        onShare: _shareReel,
        onOpenComments: (r) => _openCommentsSheet(
          title: '${ar ? 'تعليقات الريلز' : 'Reel Comments'} • ${r.author}',
          comments: r.comments,
          onAdd: (c) => setState(() => r.comments.add(c)),
        ),
      ),
      _ChatsTab(isArabic: ar, prefs: widget.prefs),
      _ProfileTab(
        isArabic: ar,
        prefs: widget.prefs,
        savedPosts: _posts.where((p) => p.saved).toList(),
        onOpenSettings: () => setState(() => _tab = 4),
      ),
      _SettingsHubTab(
        isArabic: ar,
        themeIndex: widget.themeIndex,
        prefs: widget.prefs,
        savedPostsCount: _posts.where((p) => p.saved).length,
        savedReelsCount: _reels.where((r) => r.saved).length,
        onLanguageChanged: widget.onLanguageChanged,
        onThemeChanged: widget.onThemeChanged,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        flexibleSpace: const GlossSurface(child: SizedBox.expand()),
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
        leading: const Padding(padding: EdgeInsets.all(8), child: NadeemLogoMark(size: 36, glassFrame: false)),
        title: Text(titles[_tab], style: const TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(onPressed: widget.onCycleTheme, icon: Icon(_themeIcon(widget.themeIndex))),
          IconButton(
            icon: const Icon(Icons.notifications_none_rounded),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => _NotificationsScreen(isArabic: ar, prefs: widget.prefs)),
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
          NavigationDestination(icon: const Icon(Icons.video_library_outlined), selectedIcon: const Icon(Icons.video_library), label: ar ? 'الريلز' : 'Reels'),
          NavigationDestination(icon: const Icon(Icons.chat_bubble_outline), selectedIcon: const Icon(Icons.chat_bubble), label: ar ? 'المحادثات' : 'Chats'),
          NavigationDestination(icon: const Icon(Icons.person_outline), selectedIcon: const Icon(Icons.person), label: ar ? 'الملف' : 'Profile'),
          NavigationDestination(icon: const Icon(Icons.settings_outlined), selectedIcon: const Icon(Icons.settings), label: ar ? 'الإعدادات' : 'Settings'),
        ],
      ),
    );
  }
}

class _HomeFeedTab extends StatelessWidget {
  final bool isArabic;
  final List<String> stories;
  final List<PostItem> posts;
  final VoidCallback onAddStory;
  final VoidCallback onOpenCreate;
  final ValueChanged<PostItem> onToggleLike;
  final ValueChanged<PostItem> onToggleSave;
  final ValueChanged<PostItem> onShare;
  final ValueChanged<PostItem> onOpenComments;

  const _HomeFeedTab({
    required this.isArabic,
    required this.stories,
    required this.posts,
    required this.onAddStory,
    required this.onOpenCreate,
    required this.onToggleLike,
    required this.onToggleSave,
    required this.onShare,
    required this.onOpenComments,
  });

  @override
  Widget build(BuildContext context) {
    final ar = isArabic;

    return ListView(
      padding: const EdgeInsets.only(bottom: 20),
      children: [
        SizedBox(
          height: 98,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            scrollDirection: Axis.horizontal,
            itemCount: stories.length + 1,
            separatorBuilder: (_, __) => const SizedBox(width: 14),
            itemBuilder: (_, i) {
              final isAdd = i == 0;
              final label = isAdd ? (ar ? 'إضافة' : 'Add') : stories[i - 1];
              return GestureDetector(
                onTap: isAdd ? onAddStory : null,
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(2.5),
                      decoration: BoxDecoration(shape: BoxShape.circle, gradient: nadeemGlossGradient()),
                      child: CircleAvatar(
                        radius: 26,
                        backgroundColor: Colors.white,
                        child: Icon(isAdd ? Icons.add : Icons.auto_awesome, color: NadeemColors.primary),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                  ],
                ),
              );
            },
          ),
        ),
        ListTile(
          tileColor: Theme.of(context).colorScheme.surface,
          leading: const CircleAvatar(backgroundColor: NadeemColors.primary, child: Icon(Icons.person, color: Colors.white)),
          title: Text(ar ? 'ما الذي يدور في ذهنك؟' : 'What is on your mind?'),
          trailing: FilledButton.icon(
            style: FilledButton.styleFrom(backgroundColor: NadeemColors.primary),
            onPressed: onOpenCreate,
            icon: const Icon(Icons.add, size: 18),
            label: Text(ar ? 'نشر' : 'Post'),
          ),
        ),
        const SizedBox(height: 8),
        for (final p in posts) ...[
          Container(
            color: Theme.of(context).colorScheme.surface,
            margin: const EdgeInsets.only(bottom: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ListTile(
                  leading: const CircleAvatar(backgroundColor: NadeemColors.deep, child: Icon(Icons.person, color: Colors.white)),
                  title: Text(p.author, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('${p.timeLabel} • ${p.text}'),
                  trailing: IconButton(
                    icon: Icon(p.saved ? Icons.bookmark : Icons.bookmark_border, color: p.saved ? NadeemColors.primary : null),
                    onPressed: () => onToggleSave(p),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: AspectRatio(
                      aspectRatio: p.mediaType == 'video' ? (9 / 16) : p.aspectRatio.clamp(0.56, 1.9),
                      child: GlossSurface(
                        child: Center(
                          child: Icon(
                            p.mediaType == 'video' ? Icons.play_circle_fill : Icons.image,
                            color: Colors.white,
                            size: 62,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  child: Row(
                    children: [
                      TextButton.icon(
                        onPressed: () => onToggleLike(p),
                        icon: Icon(p.liked ? Icons.favorite : Icons.favorite_border, color: Colors.red),
                        label: Text('${p.likes}'),
                      ),
                      TextButton.icon(
                        onPressed: () => onOpenComments(p),
                        icon: const Icon(Icons.chat_bubble_outline),
                        label: Text('${p.comments.length}'),
                      ),
                      TextButton.icon(
                        onPressed: () => onShare(p),
                        icon: const Icon(Icons.share_outlined),
                        label: Text('${p.shares}'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _ReelsTab extends StatelessWidget {
  final List<ReelItem> reels;
  final ValueChanged<ReelItem> onToggleLike;
  final ValueChanged<ReelItem> onToggleSave;
  final ValueChanged<ReelItem> onShare;
  final ValueChanged<ReelItem> onOpenComments;

  const _ReelsTab({
    required this.reels,
    required this.onToggleLike,
    required this.onToggleSave,
    required this.onShare,
    required this.onOpenComments,
  });

  @override
  Widget build(BuildContext context) {
    return PageView.builder(
      scrollDirection: Axis.vertical,
      itemCount: reels.length,
      itemBuilder: (_, i) {
        final r = reels[i];
        return GlossSurface(
          height: double.infinity,
          child: Stack(
            children: [
              Center(
                child: AspectRatio(
                  aspectRatio: 9 / 16,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.play_circle_outline, size: 84, color: Colors.white),
                      const SizedBox(height: 8),
                      Text('REEL ${r.duration}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ),
              Positioned(
                left: 16,
                right: 76,
                bottom: 24,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(r.author, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 17)),
                    const SizedBox(height: 4),
                    Text(r.caption, style: const TextStyle(color: Colors.white)),
                  ],
                ),
              ),
              Positioned(
                right: 12,
                bottom: 24,
                child: Column(
                  children: [
                    IconButton(
                      onPressed: () => onToggleLike(r),
                      icon: Icon(r.liked ? Icons.favorite : Icons.favorite_border, color: r.liked ? Colors.red : Colors.white, size: 30),
                    ),
                    Text('${r.likes}', style: const TextStyle(color: Colors.white)),
                    IconButton(
                      onPressed: () => onOpenComments(r),
                      icon: const Icon(Icons.chat_bubble_outline, color: Colors.white, size: 28),
                    ),
                    Text('${r.comments.length}', style: const TextStyle(color: Colors.white)),
                    IconButton(
                      onPressed: () => onToggleSave(r),
                      icon: Icon(r.saved ? Icons.bookmark : Icons.bookmark_border, color: Colors.white, size: 28),
                    ),
                    IconButton(
                      onPressed: () => onShare(r),
                      icon: const Icon(Icons.share_rounded, color: Colors.white, size: 28),
                    ),
                    Text('${r.shares}', style: const TextStyle(color: Colors.white)),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ChatsTab extends StatelessWidget {
  final bool isArabic;
  final SharedPreferences prefs;
  const _ChatsTab({required this.isArabic, required this.prefs});

  @override
  Widget build(BuildContext context) {
    final ar = isArabic;
    final contacts = [
      (ar ? 'أحمد محمد' : 'Ahmed Mohammed', ar ? 'حسناً، نلتقي غداً؟' : 'See you tomorrow?'),
      (ar ? 'مريم خالد' : 'Maryam Khaled', ar ? 'ممتاز، شكراً لك' : 'Great, thanks!'),
      (ar ? 'علي حسن' : 'Ali Hassan', ar ? 'تمام، سأكون هناك' : 'I will be there'),
    ];

    return ListView.separated(
      itemCount: contacts.length,
      separatorBuilder: (_, __) => const Divider(),
      itemBuilder: (_, i) {
        final blocked = prefs.getBool('nadeem_blocked_${contacts[i].$1}') ?? false;
        return ListTile(
          leading: const CircleAvatar(backgroundColor: NadeemColors.primary, child: Icon(Icons.person, color: Colors.white)),
          title: Text(contacts[i].$1, style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Text(blocked ? (ar ? 'مستخدم محظور' : 'Blocked user') : contacts[i].$2),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: const Icon(Icons.call, color: NadeemColors.primary),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => _CallScreen(peerName: contacts[i].$1, isVideo: false, prefs: prefs, isArabic: ar)),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.videocam, color: NadeemColors.primary),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => _CallScreen(peerName: contacts[i].$1, isVideo: true, prefs: prefs, isArabic: ar)),
                ),
              ),
            ],
          ),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => _ChatRoomScreen(peerName: contacts[i].$1, isArabic: ar, prefs: prefs)),
          ),
        );
      },
    );
  }
}

class _ChatRoomScreen extends StatefulWidget {
  final String peerName;
  final bool isArabic;
  final SharedPreferences prefs;

  const _ChatRoomScreen({required this.peerName, required this.isArabic, required this.prefs});

  @override
  State<_ChatRoomScreen> createState() => _ChatRoomScreenState();
}

class _ChatRoomScreenState extends State<_ChatRoomScreen> {
  final _ctrl = TextEditingController();
  late List<String> _msgs;
  late bool _muted;
  late bool _disappearing;
  late bool _blocked;
  late bool _hideLastSeen;
  late bool _hideReadReceipts;

  @override
  void initState() {
    super.initState();
    _msgs = List<String>.from(widget.prefs.getStringList('nadeem_chat_${widget.peerName}') ?? ['مرحباً بك في نديم!']);
    _muted = widget.prefs.getBool('nadeem_mute_${widget.peerName}') ?? false;
    _disappearing = widget.prefs.getBool('nadeem_disappearing_${widget.peerName}') ?? false;
    _blocked = widget.prefs.getBool('nadeem_blocked_${widget.peerName}') ?? false;
    _hideLastSeen = widget.prefs.getBool('nadeem_hide_last_seen_${widget.peerName}') ?? false;
    _hideReadReceipts = widget.prefs.getBool('nadeem_hide_read_${widget.peerName}') ?? false;
  }

  Future<void> _send() async {
    if (_blocked) return;
    final t = _ctrl.text.trim();
    if (t.isEmpty) return;
    setState(() => _msgs.add(t));
    _ctrl.clear();
    await widget.prefs.setStringList('nadeem_chat_${widget.peerName}', _msgs);
  }

  Future<void> _clearChat() async {
    setState(() => _msgs.clear());
    await widget.prefs.setStringList('nadeem_chat_${widget.peerName}', []);
  }

  void _openPrivacySheet() {
    final ar = widget.isArabic;
    showModalBottomSheet(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(ar ? 'خصوصية المحادثة' : 'Chat Privacy', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                const Divider(),
                SwitchListTile(
                  activeColor: NadeemColors.primary,
                  value: _hideLastSeen,
                  title: Text(ar ? 'إخفاء آخر ظهور' : 'Hide last seen'),
                  onChanged: (v) async {
                    setState(() => _hideLastSeen = v);
                    setSheet(() {});
                    await widget.prefs.setBool('nadeem_hide_last_seen_${widget.peerName}', v);
                  },
                ),
                SwitchListTile(
                  activeColor: NadeemColors.primary,
                  value: _hideReadReceipts,
                  title: Text(ar ? 'إخفاء إيصالات القراءة' : 'Hide read receipts'),
                  onChanged: (v) async {
                    setState(() => _hideReadReceipts = v);
                    setSheet(() {});
                    await widget.prefs.setBool('nadeem_hide_read_${widget.peerName}', v);
                  },
                ),
                SwitchListTile(
                  activeColor: NadeemColors.primary,
                  value: _disappearing,
                  title: Text(ar ? 'الرسائل ذاتية الاختفاء (24 ساعة)' : 'Disappearing messages'),
                  onChanged: (v) async {
                    setState(() => _disappearing = v);
                    setSheet(() {});
                    await widget.prefs.setBool('nadeem_disappearing_${widget.peerName}', v);
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _openSecuritySheet() {
    final ar = widget.isArabic;
    showModalBottomSheet(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(ar ? 'أمان المحادثة' : 'Chat Security', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.verified_user, color: NadeemColors.primary),
                  title: Text(ar ? 'التشفير التام بين الطرفين' : 'End-to-end encryption'),
                  subtitle: Text(ar ? 'مفعل • رمز التحقق: ND-9482' : 'Active • ND-9482'),
                ),
                SwitchListTile(
                  activeColor: Colors.red,
                  value: _blocked,
                  title: Text(ar ? 'حظر المستخدم' : 'Block user'),
                  onChanged: (v) async {
                    setState(() => _blocked = v);
                    setSheet(() {});
                    await widget.prefs.setBool('nadeem_blocked_${widget.peerName}', v);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.flag_outlined, color: Colors.orange),
                  title: Text(ar ? 'إبلاغ عن المحادثة' : 'Report conversation'),
                  onTap: () async {
                    final navigator = Navigator.of(ctx);
                    final messenger = ScaffoldMessenger.of(context);
                    await widget.prefs.setBool('nadeem_reported_${widget.peerName}', true);
                    if (!ctx.mounted) return;
                    navigator.pop();
                    messenger.showSnackBar(
                      SnackBar(content: Text(ar ? 'تم إرسال البلاغ' : 'Report submitted')),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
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
        title: Text(widget.peerName),
        actions: [
          IconButton(
            icon: const Icon(Icons.call),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => _CallScreen(peerName: widget.peerName, isVideo: false, prefs: widget.prefs, isArabic: ar)),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.videocam),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => _CallScreen(peerName: widget.peerName, isVideo: true, prefs: widget.prefs, isArabic: ar)),
            ),
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert),
            onSelected: (val) async {
              if (val == 'mute') {
                setState(() => _muted = !_muted);
                await widget.prefs.setBool('nadeem_mute_${widget.peerName}', _muted);
              } else if (val == 'privacy') {
                _openPrivacySheet();
              } else if (val == 'security') {
                _openSecuritySheet();
              } else if (val == 'clear') {
                await _clearChat();
              }
            },
            itemBuilder: (_) => [
              PopupMenuItem(
                value: 'mute',
                child: Text(_muted ? (ar ? 'إلغاء كتم المراسلة' : 'Unmute chat') : (ar ? 'كتم المراسلة' : 'Mute chat')),
              ),
              PopupMenuItem(
                value: 'privacy',
                child: Text(ar ? 'خصوصية المحادثة' : 'Chat privacy'),
              ),
              PopupMenuItem(
                value: 'security',
                child: Text(ar ? 'الأمان والحظر' : 'Security & block'),
              ),
              PopupMenuItem(
                value: 'clear',
                child: Text(ar ? 'مسح المراسلة' : 'Clear chat', style: const TextStyle(color: Colors.red)),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: _msgs.length,
              itemBuilder: (_, i) => Align(
                alignment: AlignmentDirectional.centerStart,
                child: Container(
                  margin: const EdgeInsets.symmetric(vertical: 4),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(color: NadeemColors.primary, borderRadius: BorderRadius.circular(14)),
                  child: Text(_msgs[i], style: const TextStyle(color: Colors.white)),
                ),
              ),
            ),
          ),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _ctrl,
                  enabled: !_blocked,
                  decoration: InputDecoration(
                    hintText: _blocked ? (ar ? 'تم حظر هذا المستخدم' : 'Blocked') : (ar ? 'اكتب رسالة...' : 'Type a message...'),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14),
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.send, color: NadeemColors.primary),
                onPressed: _blocked ? null : _send,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CallScreen extends StatefulWidget {
  final String peerName;
  final bool isVideo;
  final SharedPreferences prefs;
  final bool isArabic;

  const _CallScreen({required this.peerName, required this.isVideo, required this.prefs, required this.isArabic});

  @override
  State<_CallScreen> createState() => _CallScreenState();
}

class _CallScreenState extends State<_CallScreen> {
  bool _muted = false;
  bool _camOff = false;

  @override
  void initState() {
    super.initState();
    final ringtone = widget.prefs.getString('nadeem_ringtone') ?? 'pulse';
    if (ringtone != 'silent') {
      SystemSound.play(SystemSoundType.alert);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ar = widget.isArabic;
    return Scaffold(
      body: GlossSurface(
        height: double.infinity,
        child: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 32),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 48,
                      backgroundColor: Colors.white,
                      child: Icon(widget.isVideo ? Icons.videocam : Icons.call, size: 42, color: NadeemColors.primary),
                    ),
                    const SizedBox(height: 14),
                    Text(widget.peerName, style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                    Text(
                      widget.isVideo ? (ar ? 'مكالمة فيديو...' : 'Video call...') : (ar ? 'مكالمة صوتية...' : 'Voice call...'),
                      style: const TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 36),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    IconButton.filled(
                      onPressed: () => setState(() => _muted = !_muted),
                      icon: Icon(_muted ? Icons.mic_off : Icons.mic),
                    ),
                    if (widget.isVideo)
                      IconButton.filled(
                        onPressed: () => setState(() => _camOff = !_camOff),
                        icon: Icon(_camOff ? Icons.videocam_off : Icons.videocam),
                      ),
                    FloatingActionButton(
                      backgroundColor: Colors.red,
                      onPressed: () => Navigator.pop(context),
                      child: const Icon(Icons.call_end, color: Colors.white),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileTab extends StatefulWidget {
  final bool isArabic;
  final SharedPreferences prefs;
  final List<PostItem> savedPosts;
  final VoidCallback onOpenSettings;

  const _ProfileTab({
    required this.isArabic,
    required this.prefs,
    required this.savedPosts,
    required this.onOpenSettings,
  });

  @override
  State<_ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<_ProfileTab> {
  late String _bio;
  late String _avatarPreset;
  late String _coverPreset;
  int _mediaTab = 0;

  static const _presets = [
    ('nadeem', Icons.auto_awesome),
    ('nature', Icons.landscape),
    ('travel', Icons.flight_takeoff),
    ('tech', Icons.memory),
  ];

  @override
  void initState() {
    super.initState();
    _bio = widget.prefs.getString('nadeem_bio') ?? 'الصديق ... دائماً • أحب السفر والتصوير';
    _avatarPreset = widget.prefs.getString('nadeem_avatar_preset') ?? 'nadeem';
    _coverPreset = widget.prefs.getString('nadeem_cover_preset') ?? 'nature';
  }

  IconData _presetIcon(String key) {
    for (final p in _presets) {
      if (p.$1 == key) return p.$2;
    }
    return Icons.person;
  }

  void _openEditDialog() {
    final bioCtrl = TextEditingController(text: _bio);
    var av = _avatarPreset;
    var cv = _coverPreset;
    final ar = widget.isArabic;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlg) => AlertDialog(
          title: Text(ar ? 'تعديل الملف الشخصي' : 'Edit Profile'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(controller: bioCtrl, maxLines: 2, decoration: InputDecoration(labelText: ar ? 'السيرة الذاتية' : 'Bio')),
                const SizedBox(height: 12),
                Text(ar ? 'اختيار صورة البروفايل' : 'Avatar Style', style: const TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final p in _presets)
                      ChoiceChip(
                        selected: av == p.$1,
                        label: Icon(p.$2, size: 18),
                        onSelected: (_) => setDlg(() => av = p.$1),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(ar ? 'اختيار صورة الغلاف' : 'Cover Style', style: const TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final p in _presets)
                      ChoiceChip(
                        selected: cv == p.$1,
                        label: Icon(p.$2, size: 18),
                        onSelected: (_) => setDlg(() => cv = p.$1),
                      ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text(ar ? 'إلغاء' : 'Cancel')),
            FilledButton(
              onPressed: () async {
                final navigator = Navigator.of(ctx);
                setState(() {
                  _bio = bioCtrl.text.trim();
                  _avatarPreset = av;
                  _coverPreset = cv;
                });
                await widget.prefs.setString('nadeem_bio', _bio);
                await widget.prefs.setString('nadeem_avatar_preset', _avatarPreset);
                await widget.prefs.setString('nadeem_cover_preset', _coverPreset);
                if (ctx.mounted) navigator.pop();
              },
              child: Text(ar ? 'حفظ' : 'Save'),
            ),
          ],
        ),
      ),
    );
  }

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
            GlossSurface(
              height: 155,
              child: Center(child: Icon(_presetIcon(_coverPreset), size: 54, color: Colors.white.withOpacity(0.75))),
            ),
            Positioned(
              bottom: -42,
              child: Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(shape: BoxShape.circle, color: isDark ? NadeemColors.darkBg : Colors.white),
                child: CircleAvatar(
                  radius: 42,
                  backgroundColor: NadeemColors.primary,
                  child: Icon(_presetIcon(_avatarPreset), size: 40, color: Colors.white),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 48),
        Center(child: Text(ar ? 'سارة أحمد' : 'Sara Ahmed', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold))),
        const Center(child: Text('@sara_ahmed', style: TextStyle(color: Colors.grey))),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
          child: Text(_bio, textAlign: TextAlign.center),
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _stat(ar ? 'المنشورات' : 'Posts', '487'),
            _stat(ar ? 'المتابعون' : 'Followers', '1.2K'),
            _stat(ar ? 'المتابَعون' : 'Following', '267'),
          ],
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            children: [
              Expanded(child: OutlinedButton(onPressed: _openEditDialog, child: Text(ar ? 'تعديل الملف والسيرة' : 'Edit Profile & Bio'))),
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
              (2, ar ? 'المحفوظات' : 'Saved'),
            ])
              Expanded(
                child: InkWell(
                  onTap: () => setState(() => _mediaTab = e.$1),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      border: Border(bottom: BorderSide(color: _mediaTab == e.$1 ? NadeemColors.primary : Colors.transparent, width: 2.5)),
                    ),
                    child: Text(e.$2, textAlign: TextAlign.center, style: TextStyle(fontWeight: _mediaTab == e.$1 ? FontWeight.bold : FontWeight.normal)),
                  ),
                ),
              ),
          ],
        ),
        if (_mediaTab == 2)
          widget.savedPosts.isEmpty
              ? Padding(padding: const EdgeInsets.all(20), child: Text(ar ? 'لا توجد منشورات محفوظة' : 'No saved posts', textAlign: TextAlign.center))
              : Column(
                  children: widget.savedPosts
                      .map((p) => ListTile(leading: const Icon(Icons.bookmark, color: NadeemColors.primary), title: Text(p.author), subtitle: Text(p.text)))
                      .toList(),
                )
        else
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.all(6),
            itemCount: 3,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, crossAxisSpacing: 6, mainAxisSpacing: 6),
            itemBuilder: (_, __) => const GlossSurface(borderRadius: BorderRadius.all(Radius.circular(8)), child: Center(child: Icon(Icons.photo, color: Colors.white))),
          ),
      ],
    );
  }

  Widget _stat(String label, String value) {
    return Column(
      children: [
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
      ],
    );
  }
}

class _SettingsHubTab extends StatefulWidget {
  final bool isArabic;
  final int themeIndex;
  final SharedPreferences prefs;
  final int savedPostsCount;
  final int savedReelsCount;
  final ValueChanged<bool> onLanguageChanged;
  final ValueChanged<int> onThemeChanged;

  const _SettingsHubTab({
    required this.isArabic,
    required this.themeIndex,
    required this.prefs,
    required this.savedPostsCount,
    required this.savedReelsCount,
    required this.onLanguageChanged,
    required this.onThemeChanged,
  });

  @override
  State<_SettingsHubTab> createState() => _SettingsHubTabState();
}

class _SettingsHubTabState extends State<_SettingsHubTab> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final ar = widget.isArabic;
    final items = [
      (
        ar ? 'مركز الحساب' : 'Account Center',
        ar ? 'معلوماتك الشخصية وأمان حسابك' : 'Personal info & account security',
        Icons.person_outline,
        () => Navigator.push(context, MaterialPageRoute(builder: (_) => _AccountCenterScreen(isArabic: ar, prefs: widget.prefs))),
      ),
      (
        ar ? 'الخصوصية' : 'Privacy',
        ar ? 'من يراك وماذا يرى عنك' : 'Who sees your content',
        Icons.shield_outlined,
        () => Navigator.push(context, MaterialPageRoute(builder: (_) => _PrivacyScreen(isArabic: ar, prefs: widget.prefs))),
      ),
      (
        ar ? 'الأمان' : 'Security',
        ar ? 'حماية حسابك وبياناتك' : 'Protect your account',
        Icons.lock_outline,
        () => Navigator.push(context, MaterialPageRoute(builder: (_) => _SecurityScreen(isArabic: ar, prefs: widget.prefs))),
      ),
      (
        ar ? 'الإشعارات' : 'Notifications',
        ar ? 'إدارة الإشعارات والتنبيهات' : 'Manage alerts & tones',
        Icons.notifications_none_rounded,
        () => Navigator.push(context, MaterialPageRoute(builder: (_) => _NotificationsScreen(isArabic: ar, prefs: widget.prefs))),
      ),
      (
        ar ? 'الرسائل والمكالمات' : 'Messages & Calls',
        ar ? 'من يستطيع مراسلتك والاتصال بك' : 'Messaging & call controls',
        Icons.chat_outlined,
        () => Navigator.push(context, MaterialPageRoute(builder: (_) => _PrivacyScreen(isArabic: ar, prefs: widget.prefs))),
      ),
      (
        ar ? 'مركز الخصوصية والأمان' : 'Privacy & Security Hub',
        ar ? 'دليلك لحماية حسابك وبياناتك' : 'Security overview',
        Icons.verified_user_outlined,
        () => Navigator.push(context, MaterialPageRoute(builder: (_) => _SecurityScreen(isArabic: ar, prefs: widget.prefs))),
      ),
    ].where((e) => _query.isEmpty || e.$1.contains(_query) || e.$2.contains(_query)).toList();

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        GlossSurface(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
            child: Column(
              children: [
                const Icon(Icons.settings, color: Colors.white, size: 46),
                const SizedBox(height: 6),
                Text(ar ? 'الإعدادات والخصوصية' : 'Settings & Privacy', style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                TextField(
                  onChanged: (v) => setState(() => _query = v.trim()),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.white,
                    prefixIcon: const Icon(Icons.search),
                    hintText: ar ? 'ابحث في الإعدادات...' : 'Search settings...',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        _card(
          context,
          children: [
            ListTile(title: Text(ar ? 'المنشورات المحفوظة' : 'Saved Posts'), trailing: Text('${widget.savedPostsCount}')),
            const Divider(),
            ListTile(title: Text(ar ? 'مقاطع الفيديو المحفوظة' : 'Saved Reels'), trailing: Text('${widget.savedReelsCount}')),
            const Divider(),
            Padding(
              padding: const EdgeInsets.all(12),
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
              activeColor: NadeemColors.primary,
              value: ar,
              onChanged: widget.onLanguageChanged,
              title: Text(ar ? 'اللغة العربية (RTL)' : 'Arabic (RTL)'),
            ),
          ],
        ),
        _card(
          context,
          children: [
            for (var i = 0; i < items.length; i++) ...[
              ListTile(
                leading: CircleAvatar(
                  backgroundColor: NadeemColors.primary.withOpacity(0.14),
                  child: Icon(items[i].$3, color: NadeemColors.primary),
                ),
                title: Text(items[i].$1, style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(items[i].$2),
                trailing: const Icon(Icons.chevron_right),
                onTap: items[i].$4,
              ),
              if (i < items.length - 1) const Divider(),
            ],
          ],
        ),
      ],
    );
  }

  Widget _card(BuildContext context, {required List<Widget> children}) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: NadeemColors.primary.withOpacity(0.22)),
      ),
      child: Column(children: children),
    );
  }
}

class _PrivacyScreen extends StatelessWidget {
  final bool isArabic;
  final SharedPreferences prefs;
  const _PrivacyScreen({required this.isArabic, required this.prefs});

  @override
  Widget build(BuildContext context) {
    final ar = isArabic;
    return Scaffold(
      appBar: AppBar(
        flexibleSpace: const GlossSurface(child: SizedBox.expand()),
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        title: Text(ar ? 'الخصوصية' : 'Privacy'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          _PrefSwitch(prefs: prefs, k: 'priv_online', label: ar ? 'إظهار حالة الاتصال' : 'Online status', def: true),
          const Divider(),
          _PrefSwitch(prefs: prefs, k: 'priv_messages', label: ar ? 'السماح بالرسائل من الأصدقاء فقط' : 'Messages from friends', def: true),
          const Divider(),
          _PrefSwitch(prefs: prefs, k: 'priv_last_seen', label: ar ? 'إظهار آخر ظهور لك' : 'Show last seen', def: true),
          const Divider(),
          _PrefSwitch(prefs: prefs, k: 'priv_requests', label: ar ? 'استقبال طلبات الصداقة' : 'Friend requests', def: true),
          const Divider(),
          _PrefSwitch(prefs: prefs, k: 'priv_read', label: ar ? 'إيصالات قراءة الرسائل' : 'Read receipts', def: true),
        ],
      ),
    );
  }
}

class _SecurityScreen extends StatelessWidget {
  final bool isArabic;
  final SharedPreferences prefs;
  const _SecurityScreen({required this.isArabic, required this.prefs});

  @override
  Widget build(BuildContext context) {
    final ar = isArabic;
    return Scaffold(
      appBar: AppBar(
        flexibleSpace: const GlossSurface(child: SizedBox.expand()),
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        title: Text(ar ? 'الأمان' : 'Security'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          _PrefSwitch(prefs: prefs, k: 'sec_2fa', label: ar ? 'المصادقة الثنائية' : 'Two-factor auth', def: true),
          const Divider(),
          _PrefSwitch(prefs: prefs, k: 'sec_alerts', label: ar ? 'تنبيهات تسجيل الدخول' : 'Login alerts', def: true),
          const Divider(),
          _PrefSwitch(prefs: prefs, k: 'sec_e2ee', label: ar ? 'تشفير المراسلات التام' : 'End-to-end encryption', def: true),
          const SizedBox(height: 14),
          GlossSurface(
            borderRadius: BorderRadius.circular(14),
            child: ListTile(
              leading: const Icon(Icons.verified_user, color: Colors.white, size: 32),
              title: Text(ar ? 'حسابك آمن' : 'Your account is secure', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              subtitle: Text(ar ? 'جميع إعدادات الأمان مفعلة' : 'All security protections active', style: const TextStyle(color: Colors.white70)),
            ),
          ),
        ],
      ),
    );
  }
}

class _AccountCenterScreen extends StatefulWidget {
  final bool isArabic;
  final SharedPreferences prefs;
  const _AccountCenterScreen({required this.isArabic, required this.prefs});

  @override
  State<_AccountCenterScreen> createState() => _AccountCenterScreenState();
}

class _AccountCenterScreenState extends State<_AccountCenterScreen> {
  late TextEditingController _nameCtrl;
  late TextEditingController _emailCtrl;
  late TextEditingController _phoneCtrl;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.prefs.getString('nadeem_acc_name') ?? 'سارة أحمد');
    _emailCtrl = TextEditingController(text: widget.prefs.getString('nadeem_acc_email') ?? 'sara@nadeem.app');
    _phoneCtrl = TextEditingController(text: widget.prefs.getString('nadeem_acc_phone') ?? '+966 50 123 4567');
  }

  @override
  Widget build(BuildContext context) {
    final ar = widget.isArabic;
    return Scaffold(
      appBar: AppBar(
        flexibleSpace: const GlossSurface(child: SizedBox.expand()),
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        title: Text(ar ? 'مركز الحساب' : 'Account Center'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(controller: _nameCtrl, decoration: InputDecoration(labelText: ar ? 'الاسم' : 'Name', border: const OutlineInputBorder())),
          const SizedBox(height: 12),
          TextField(controller: _emailCtrl, decoration: InputDecoration(labelText: ar ? 'البريد الإلكتروني' : 'Email', border: const OutlineInputBorder())),
          const SizedBox(height: 12),
          TextField(controller: _phoneCtrl, decoration: InputDecoration(labelText: ar ? 'رقم الهاتف' : 'Phone', border: const OutlineInputBorder())),
          const SizedBox(height: 18),
          GlossSurface(
            height: 48,
            borderRadius: BorderRadius.circular(12),
            child: TextButton(
              onPressed: () async {
                final messenger = ScaffoldMessenger.of(context);
                await widget.prefs.setString('nadeem_acc_name', _nameCtrl.text.trim());
                await widget.prefs.setString('nadeem_acc_email', _emailCtrl.text.trim());
                await widget.prefs.setString('nadeem_acc_phone', _phoneCtrl.text.trim());
                if (!context.mounted) return;
                messenger.showSnackBar(
                  SnackBar(content: Text(ar ? 'تم حفظ التغييرات' : 'Changes saved')),
                );
              },
              child: Text(ar ? 'حفظ التغييرات' : 'Save Changes', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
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

class _NotificationsScreen extends StatefulWidget {
  final bool isArabic;
  final SharedPreferences prefs;
  const _NotificationsScreen({required this.isArabic, required this.prefs});

  @override
  State<_NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<_NotificationsScreen> {
  late String _tone;

  @override
  void initState() {
    super.initState();
    _tone = widget.prefs.getString('nadeem_ringtone') ?? 'pulse';
  }

  Future<void> _selectTone(String key) async {
    setState(() => _tone = key);
    await widget.prefs.setString('nadeem_ringtone', key);
    if (key != 'silent') {
      SystemSound.play(SystemSoundType.alert);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ar = widget.isArabic;
    final tones = [
      ('pulse', ar ? 'نبض نديم (افتراضي)' : 'Nadeem Pulse'),
      ('classic', ar ? 'رنين كلاسيكي' : 'Classic Ring'),
      ('silent', ar ? 'صامت' : 'Silent'),
    ];

    return Scaffold(
      appBar: AppBar(
        flexibleSpace: const GlossSurface(child: SizedBox.expand()),
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        title: Text(ar ? 'الإشعارات والنغمات' : 'Notifications & Tones'),
      ),
      body: ListView(
        children: [
          _PrefSwitch(prefs: widget.prefs, k: 'n_posts', label: ar ? 'إشعارات المنشورات' : 'Post alerts', def: true),
          const Divider(),
          _PrefSwitch(prefs: widget.prefs, k: 'n_msgs', label: ar ? 'إشعارات الرسائل' : 'Message alerts', def: true),
          const Divider(),
          _PrefSwitch(prefs: widget.prefs, k: 'n_friends', label: ar ? 'إشعارات الأصدقاء' : 'Friend alerts', def: true),
          const Divider(),
          _PrefSwitch(prefs: widget.prefs, k: 'n_groups', label: ar ? 'إشعارات المجموعات' : 'Group alerts', def: true),
          const Divider(),
          _PrefSwitch(prefs: widget.prefs, k: 'n_reactions', label: ar ? 'إشعارات التفاعلات' : 'Reaction alerts', def: true),
          const Divider(),
          _PrefSwitch(prefs: widget.prefs, k: 'n_security', label: ar ? 'إشعارات الأمان' : 'Security alerts', def: true),
          const Divider(),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
            child: Text(ar ? 'نغمة التطبيق' : 'App Ringtone', style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
          for (final t in tones)
            RadioListTile<String>(
              value: t.$1,
              groupValue: _tone,
              activeColor: NadeemColors.primary,
              title: Text(t.$2),
              secondary: IconButton(icon: const Icon(Icons.volume_up), onPressed: () => _selectTone(t.$1)),
              onChanged: (v) {
                if (v != null) _selectTone(v);
              },
            ),
        ],
      ),
    );
  }
}
