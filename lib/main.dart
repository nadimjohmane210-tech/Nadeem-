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
        : const [NadeemColors.sky, NadeemColors.glow, NadeemColors.primary, NadeemColors.deep],
  );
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

class PhotoEditSpec {
  final String cropPreset; // 'free', '1:1', '4:5', '16:9'
  final String filterName; // 'none', 'nadeem', 'warm', 'bw', 'cinema'
  final double brightness; // -0.4 .. 0.4
  final double contrast; // 0.6 .. 1.6
  final String overlayText;
  final int overlayColorIndex;
  final double textX;
  final double textY;

  const PhotoEditSpec({
    this.cropPreset = 'free',
    this.filterName = 'none',
    this.brightness = 0.0,
    this.contrast = 1.0,
    this.overlayText = '',
    this.overlayColorIndex = 0,
    this.textX = 0.5,
    this.textY = 0.78,
  });

  double get aspectRatio {
    switch (cropPreset) {
      case '1:1':
        return 1.0;
      case '4:5':
        return 0.8;
      case '16:9':
        return 16 / 9;
      default:
        return 1.25;
    }
  }

  PhotoEditSpec copyWith({
    String? cropPreset,
    String? filterName,
    double? brightness,
    double? contrast,
    String? overlayText,
    int? overlayColorIndex,
    double? textX,
    double? textY,
  }) {
    return PhotoEditSpec(
      cropPreset: cropPreset ?? this.cropPreset,
      filterName: filterName ?? this.filterName,
      brightness: brightness ?? this.brightness,
      contrast: contrast ?? this.contrast,
      overlayText: overlayText ?? this.overlayText,
      overlayColorIndex: overlayColorIndex ?? this.overlayColorIndex,
      textX: textX ?? this.textX,
      textY: textY ?? this.textY,
    );
  }

  Map<String, dynamic> toMap() => {
        'cropPreset': cropPreset,
        'filterName': filterName,
        'brightness': brightness,
        'contrast': contrast,
        'overlayText': overlayText,
        'overlayColorIndex': overlayColorIndex,
        'textX': textX,
        'textY': textY,
      };

  factory PhotoEditSpec.fromMap(Map<String, dynamic> m) => PhotoEditSpec(
        cropPreset: (m['cropPreset'] as String?) ?? 'free',
        filterName: (m['filterName'] as String?) ?? 'none',
        brightness: ((m['brightness'] as num?) ?? 0.0).toDouble(),
        contrast: ((m['contrast'] as num?) ?? 1.0).toDouble(),
        overlayText: (m['overlayText'] as String?) ?? '',
        overlayColorIndex: (m['overlayColorIndex'] as int?) ?? 0,
        textX: ((m['textX'] as num?) ?? 0.5).toDouble(),
        textY: ((m['textY'] as num?) ?? 0.78).toDouble(),
      );
}

List<double> _buildColorMatrix(PhotoEditSpec spec) {
  final c = spec.contrast;
  final b = spec.brightness * 255.0;
  final t = (1.0 - c) * 128.0 + b;

  List<double> base = [
    c, 0, 0, 0, t,
    0, c, 0, 0, t,
    0, 0, c, 0, t,
    0, 0, 0, 1, 0,
  ];

  switch (spec.filterName) {
    case 'nadeem':
      base = [
        0.75 * c, 0, 0, 0, t,
        0, 1.12 * c, 0, 0, t + 6,
        0, 0, 1.18 * c, 0, t + 10,
        0, 0, 0, 1, 0,
      ];
      break;
    case 'warm':
      base = [
        1.22 * c, 0, 0, 0, t + 10,
        0, 1.02 * c, 0, 0, t + 4,
        0, 0, 0.80 * c, 0, t,
        0, 0, 0, 1, 0,
      ];
      break;
    case 'bw':
      base = [
        0.33 * c, 0.33 * c, 0.33 * c, 0, t,
        0.33 * c, 0.33 * c, 0.33 * c, 0, t,
        0.33 * c, 0.33 * c, 0.33 * c, 0, t,
        0, 0, 0, 1, 0,
      ];
      break;
    case 'cinema':
      base = [
        1.10 * c, 0, 0.08, 0, t - 6,
        0, 0.96 * c, 0.05, 0, t,
        0.08, 0, 1.16 * c, 0, t + 8,
        0, 0, 0, 1, 0,
      ];
      break;
    default:
      break;
  }
  return base;
}

class EditedPhotoPreview extends StatelessWidget {
  final String imageUrl;
  final PhotoEditSpec spec;

  const EditedPhotoPreview({
    super.key,
    required this.imageUrl,
    required this.spec,
  });

  Color _textColor() {
    switch (spec.overlayColorIndex) {
      case 1:
        return const Color(0xFFFFEB3B);
      case 2:
        return const Color(0xFF72F2F7);
      case 3:
        return const Color(0xFFFF5252);
      default:
        return Colors.white;
    }
  }

  @override
  Widget build(BuildContext context) {
    final matrix = _buildColorMatrix(spec);

    return AspectRatio(
      aspectRatio: spec.aspectRatio.clamp(0.56, 1.9),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Stack(
          fit: StackFit.expand,
          children: [
            ColorFiltered(
              colorFilter: ColorFilter.matrix(matrix),
              child: imageUrl.isNotEmpty
                  ? Image.network(
                      imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const GlossSurface(
                        child: Center(child: Icon(Icons.image, color: Colors.white, size: 54)),
                      ),
                    )
                  : const GlossSurface(
                      child: Center(child: Icon(Icons.image, color: Colors.white, size: 54)),
                    ),
            ),
            if (spec.overlayText.trim().isNotEmpty)
              Align(
                alignment: Alignment((spec.textX * 2) - 1, (spec.textY * 2) - 1),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.42),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    spec.overlayText,
                    style: TextStyle(color: _textColor(), fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class PhotoEditorSheet extends StatefulWidget {
  final String imageUrl;
  final PhotoEditSpec initialSpec;
  final bool isArabic;
  final ValueChanged<PhotoEditSpec> onApply;

  const PhotoEditorSheet({
    super.key,
    required this.imageUrl,
    required this.initialSpec,
    required this.isArabic,
    required this.onApply,
  });

  @override
  State<PhotoEditorSheet> createState() => _PhotoEditorSheetState();
}

class _PhotoEditorSheetState extends State<PhotoEditorSheet> {
  late PhotoEditSpec _spec;
  int _toolTab = 0;
  late TextEditingController _textCtrl;

  @override
  void initState() {
    super.initState();
    _spec = widget.initialSpec;
    _textCtrl = TextEditingController(text: _spec.overlayText);
  }

  @override
  void dispose() {
    _textCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ar = widget.isArabic;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: 14,
          right: 14,
          top: 12,
          bottom: MediaQuery.of(context).viewInsets.bottom + 14,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Text(ar ? 'تعديل الصورة قبل النشر' : 'Edit Photo', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                  const Spacer(),
                  TextButton(
                    onPressed: () {
                      setState(() {
                        _spec = const PhotoEditSpec();
                        _textCtrl.clear();
                      });
                    },
                    child: Text(ar ? 'إعادة ضبط' : 'Reset'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              LayoutBuilder(
                builder: (ctx, box) => GestureDetector(
                  onPanUpdate: (d) {
                    if (_spec.overlayText.trim().isEmpty) return;
                    final nx = (_spec.textX + d.delta.dx / box.maxWidth).clamp(0.15, 0.85);
                    final ny = (_spec.textY + d.delta.dy / 240).clamp(0.15, 0.88);
                    setState(() => _spec = _spec.copyWith(textX: nx, textY: ny));
                  },
                  child: EditedPhotoPreview(imageUrl: widget.imageUrl, spec: _spec),
                ),
              ),
              const SizedBox(height: 10),
              SegmentedButton<int>(
                segments: [
                  ButtonSegment(value: 0, label: Text(ar ? 'قص' : 'Crop')),
                  ButtonSegment(value: 1, label: Text(ar ? 'فلتر' : 'Filter')),
                  ButtonSegment(value: 2, label: Text(ar ? 'تأثيرات' : 'FX')),
                  ButtonSegment(value: 3, label: Text(ar ? 'نص' : 'Text')),
                ],
                selected: {_toolTab},
                onSelectionChanged: (s) => setState(() => _toolTab = s.first),
              ),
              const SizedBox(height: 10),
              if (_toolTab == 0)
                Wrap(
                  spacing: 8,
                  children: [
                    for (final c in [('free', ar ? 'حر' : 'Free'), ('1:1', '1:1'), ('4:5', '4:5'), ('16:9', '16:9')])
                      ChoiceChip(
                        label: Text(c.$2),
                        selected: _spec.cropPreset == c.$1,
                        onSelected: (_) => setState(() => _spec = _spec.copyWith(cropPreset: c.$1)),
                      ),
                  ],
                )
              else if (_toolTab == 1)
                Wrap(
                  spacing: 8,
                  children: [
                    for (final f in [
                      ('none', ar ? 'بدون' : 'None'),
                      ('nadeem', ar ? 'نديم' : 'Nadeem'),
                      ('warm', ar ? 'دافئ' : 'Warm'),
                      ('bw', ar ? 'أبيض وأسود' : 'B&W'),
                      ('cinema', ar ? 'سينمائي' : 'Cinema'),
                    ])
                      ChoiceChip(
                        label: Text(f.$2),
                        selected: _spec.filterName == f.$1,
                        onSelected: (_) => setState(() => _spec = _spec.copyWith(filterName: f.$1)),
                      ),
                  ],
                )
              else if (_toolTab == 2) ...[
                Row(
                  children: [
                    Text(ar ? 'السطوع' : 'Brightness'),
                    Expanded(
                      child: Slider(
                        min: -0.4,
                        max: 0.4,
                        value: _spec.brightness,
                        onChanged: (v) => setState(() => _spec = _spec.copyWith(brightness: v)),
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    Text(ar ? 'التباين' : 'Contrast'),
                    Expanded(
                      child: Slider(
                        min: 0.6,
                        max: 1.6,
                        value: _spec.contrast,
                        onChanged: (v) => setState(() => _spec = _spec.copyWith(contrast: v)),
                      ),
                    ),
                  ],
                ),
              ] else ...[
                TextField(
                  controller: _textCtrl,
                  decoration: InputDecoration(
                    labelText: ar ? 'اكتب نصاً (اسحبه فوق الصورة)' : 'Add text (drag on photo)',
                    border: const OutlineInputBorder(),
                  ),
                  onChanged: (v) => setState(() => _spec = _spec.copyWith(overlayText: v)),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    for (var i = 0; i < 4; i++)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: GestureDetector(
                          onTap: () => setState(() => _spec = _spec.copyWith(overlayColorIndex: i)),
                          child: CircleAvatar(
                            radius: 14,
                            backgroundColor: [Colors.white, Colors.yellow, NadeemColors.sky, Colors.redAccent][i],
                            child: _spec.overlayColorIndex == i ? const Icon(Icons.check, size: 16, color: Colors.black) : null,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
              const SizedBox(height: 12),
              GlossSurface(
                height: 48,
                borderRadius: BorderRadius.circular(12),
                child: TextButton(
                  onPressed: () {
                    widget.onApply(_spec);
                    Navigator.pop(context);
                  },
                  child: Text(ar ? 'اعتماد التعديلات' : 'Apply Edits', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class PostItem {
  final String id;
  final String author;
  final String timeLabel;
  final String text;
  final String mediaType; // 'none', 'image', 'video'
  final String mediaUrl;
  final double aspectRatio;
  final PhotoEditSpec photoEdit;
  int likes;
  bool liked;
  bool saved;
  final List<String> comments;

  PostItem({
    required this.id,
    required this.author,
    required this.timeLabel,
    required this.text,
    required this.mediaType,
    required this.mediaUrl,
    required this.aspectRatio,
    this.photoEdit = const PhotoEditSpec(),
    required this.likes,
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
        'mediaUrl': mediaUrl,
        'aspectRatio': aspectRatio,
        'photoEdit': photoEdit.toMap(),
        'likes': likes,
        'liked': liked,
        'saved': saved,
        'comments': comments,
      };

  factory PostItem.fromMap(Map<String, dynamic> m) => PostItem(
        id: m['id'] as String,
        author: m['author'] as String,
        timeLabel: m['timeLabel'] as String,
        text: m['text'] as String,
        mediaType: (m['mediaType'] as String?) ?? 'none',
        mediaUrl: (m['mediaUrl'] as String?) ?? '',
        aspectRatio: ((m['aspectRatio'] as num?) ?? 1.25).toDouble(),
        photoEdit: m['photoEdit'] is Map
            ? PhotoEditSpec.fromMap(Map<String, dynamic>.from(m['photoEdit'] as Map))
            : const PhotoEditSpec(),
        likes: (m['likes'] as int?) ?? 0,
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
  bool liked;
  bool saved;
  final List<String> comments;

  ReelItem({
    required this.id,
    required this.author,
    required this.caption,
    required this.duration,
    required this.likes,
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
  int _stage = 2;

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

    final Widget home = _stage == 0
        ? _WelcomeScreen(
            isArabic: _isArabic,
            themeIndex: _themeIndex,
            onCycleTheme: _cycleTheme,
            onToggleLang: () => _setLanguage(!_isArabic),
            onSkip: () => setState(() => _stage = 2),
          )
        : NadeemShell(
            isArabic: _isArabic,
            themeIndex: _themeIndex,
            prefs: widget.prefs,
            onLanguageChanged: _setLanguage,
            onThemeChanged: _setTheme,
            onCycleTheme: _cycleTheme,
            onLogout: () => setState(() => _stage = 0),
          );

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
        dividerTheme: DividerThemeData(color: NadeemColors.primary.withOpacity(0.14), thickness: 1, space: 1),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: darkScheme,
        scaffoldBackgroundColor: NadeemColors.darkBg,
        dividerTheme: DividerThemeData(color: NadeemColors.glow.withOpacity(0.16), thickness: 1, space: 1),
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

class _WelcomeScreen extends StatelessWidget {
  final bool isArabic;
  final int themeIndex;
  final VoidCallback onCycleTheme;
  final VoidCallback onToggleLang;
  final VoidCallback onSkip;

  const _WelcomeScreen({
    required this.isArabic,
    required this.themeIndex,
    required this.onCycleTheme,
    required this.onToggleLang,
    required this.onSkip,
  });

  @override
  Widget build(BuildContext context) {
    final ar = isArabic;
    return Scaffold(
      body: GlossSurface(
        height: double.infinity,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(onPressed: onCycleTheme, icon: Icon(_themeIcon(themeIndex), color: Colors.white)),
                    TextButton(
                      onPressed: onToggleLang,
                      child: Text(ar ? 'EN' : 'العربية', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
                const Spacer(),
                const NadeemLogoMark(size: 112),
                const SizedBox(height: 16),
                const Text('NADEEM', style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w900)),
                Text(ar ? 'تواصل .. أصدقاء .. مجتمع أفضل' : 'Connect .. Friends', style: const TextStyle(color: Colors.white)),
                const Spacer(),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    style: FilledButton.styleFrom(backgroundColor: Colors.white, foregroundColor: NadeemColors.deep),
                    onPressed: onSkip,
                    child: Text(ar ? 'الدخول إلى نديم' : 'Enter NADEEM'),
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
  int _tab = 0;
  late List<PostItem> _posts;
  late List<ReelItem> _reels;

  @override
  void initState() {
    super.initState();
    _posts = _loadPosts();
    _reels = [
      ReelItem(
        id: 'r1',
        author: 'سارة أحمد',
        caption: 'جولة سريعة في الطبيعة مع أصدقاء نديم',
        duration: '0:18',
        likes: 340,
        liked: false,
        saved: widget.prefs.getBool('nadeem_reel_saved_r1') ?? false,
        comments: ['جميل جداً!', 'مكان رائع'],
      ),
      ReelItem(
        id: 'r2',
        author: 'أحمد محمد',
        caption: 'مقطع عمودي بكامل الشاشة بدون قص',
        duration: '0:24',
        likes: 192,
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
        text: 'يوم رائع في الطبيعة — اضغط على القلب للتفاعل أو التعليق أو الحفظ.',
        mediaType: 'image',
        mediaUrl: '',
        aspectRatio: 1.45,
        photoEdit: const PhotoEditSpec(filterName: 'nadeem', overlayText: 'نديم', textX: 0.5, textY: 0.8),
        likes: 128,
        liked: false,
        saved: false,
        comments: ['لقطة رائعة', 'أحسنت'],
      ),
      PostItem(
        id: 'p2',
        author: 'أحمد محمد',
        timeLabel: 'منذ 3 ساعات',
        text: 'فيديو عمودي بنسبة 9:16 يعرض بحجمه الطبيعي دون تقييد.',
        mediaType: 'video',
        mediaUrl: '',
        aspectRatio: 0.68,
        likes: 76,
        liked: false,
        saved: false,
        comments: ['واضح وسلس'],
      ),
    ];
  }

  Future<void> _savePosts() async {
    await widget.prefs.setString('nadeem_posts_v2', jsonEncode(_posts.map((e) => e.toMap()).toList()));
  }

  void _openCreatePostSheet() {
    final ar = widget.isArabic;
    final textCtrl = TextEditingController();
    final urlCtrl = TextEditingController();
    String mediaType = 'image';
    double ratio = 1.25;
    PhotoEditSpec photoEdit = const PhotoEditSpec();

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
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(ar ? 'نشر منشور / صورة / فيديو' : 'Create Post', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                TextField(
                  controller: textCtrl,
                  maxLines: 3,
                  decoration: InputDecoration(
                    hintText: ar ? 'ما الذي يدور في ذهنك؟' : 'What is on your mind?',
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                SegmentedButton<String>(
                  segments: [
                    ButtonSegment(value: 'none', label: Text(ar ? 'نص' : 'Text')),
                    ButtonSegment(value: 'image', label: Text(ar ? 'صورة' : 'Photo')),
                    ButtonSegment(value: 'video', label: Text(ar ? 'فيديو' : 'Video')),
                  ],
                  selected: {mediaType},
                  onSelectionChanged: (s) => setSheet(() => mediaType = s.first),
                ),
                if (mediaType != 'none') ...[
                  const SizedBox(height: 10),
                  TextField(
                    controller: urlCtrl,
                    decoration: InputDecoration(
                      labelText: ar ? 'رابط الوسائط (اختياري للمعاينة)' : 'Media URL (optional)',
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  if (mediaType == 'image') ...[
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      icon: const Icon(Icons.auto_fix_high),
                      label: Text(ar ? 'تعديل الصورة (قص / فلتر / تأثيرات / نص)' : 'Edit Photo'),
                      onPressed: () {
                        showModalBottomSheet(
                          context: context,
                          isScrollControlled: true,
                          builder: (_) => PhotoEditorSheet(
                            imageUrl: urlCtrl.text.trim(),
                            initialSpec: photoEdit,
                            isArabic: ar,
                            onApply: (edited) {
                              setSheet(() {
                                photoEdit = edited;
                                ratio = edited.aspectRatio;
                              });
                            },
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 8),
                    EditedPhotoPreview(imageUrl: urlCtrl.text.trim(), spec: photoEdit),
                  ] else ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Text(ar ? 'نسبة العرض للارتفاع:' : 'Aspect ratio:'),
                        Expanded(
                          child: Slider(
                            min: 0.56,
                            max: 1.9,
                            value: ratio,
                            onChanged: (v) => setSheet(() => ratio = v),
                          ),
                        ),
                        Text(ratio.toStringAsFixed(2)),
                      ],
                    ),
                  ],
                ],
                const SizedBox(height: 12),
                GlossSurface(
                  height: 48,
                  borderRadius: BorderRadius.circular(12),
                  child: TextButton(
                    onPressed: () {
                      final body = textCtrl.text.trim().isEmpty
                          ? (ar ? 'منشور جديد في نديم' : 'New NADEEM post')
                          : textCtrl.text.trim();
                      setState(() {
                        _posts.insert(
                          0,
                          PostItem(
                            id: 'p_${DateTime.now().millisecondsSinceEpoch}',
                            author: ar ? 'سارة أحمد' : 'Sara Ahmed',
                            timeLabel: ar ? 'الآن' : 'Just now',
                            text: body,
                            mediaType: mediaType,
                            mediaUrl: urlCtrl.text.trim(),
                            aspectRatio: mediaType == 'image' ? photoEdit.aspectRatio : ratio,
                            photoEdit: photoEdit,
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
                    child: Text(ar ? 'نشر الآن' : 'Publish', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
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
                constraints: const BoxConstraints(maxHeight: 240),
                child: comments.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(ar ? 'لا توجد تعليقات بعد' : 'No comments yet', textAlign: TextAlign.center),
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

  @override
  Widget build(BuildContext context) {
    final ar = widget.isArabic;
    final titles = [
      'NADEEM',
      ar ? 'الريلز' : 'Reels',
      ar ? 'المحادثات' : 'Chats',
      ar ? 'الملف الشخصي' : 'Profile',
      ar ? 'المجموعات والإعدادات' : 'Groups & Settings',
    ];

    final pages = [
      _HomeFeedTab(
        isArabic: ar,
        posts: _posts,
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
        onOpenComments: (p) => _openCommentsSheet(
          title: '${ar ? 'تعليقات' : 'Comments'} • ${p.author}',
          comments: p.comments,
          onAdd: (c) {
            setState(() => p.comments.add(c));
            _savePosts();
          },
        ),
        onOpenCreate: _openCreatePostSheet,
      ),
      _ReelsTab(
        isArabic: ar,
        reels: _reels,
        onToggleLike: (r) => setState(() {
          r.liked = !r.liked;
          r.likes += r.liked ? 1 : -1;
        }),
        onToggleSave: (r) async {
          setState(() => r.saved = !r.saved);
          await widget.prefs.setBool('nadeem_reel_saved_${r.id}', r.saved);
        },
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
        onOpenGroupsAndSettings: () => setState(() => _tab = 4),
      ),
      _GroupsAndSettingsTab(
        isArabic: ar,
        themeIndex: widget.themeIndex,
        prefs: widget.prefs,
        savedPosts: _posts.where((p) => p.saved).toList(),
        savedReels: _reels.where((r) => r.saved).toList(),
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
        title: Text(titles[_tab], style: const TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(onPressed: widget.onCycleTheme, icon: Icon(_themeIcon(widget.themeIndex))),
          IconButton(
            icon: const Icon(Icons.notifications_none_rounded),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => _NotificationsAndRingtonesScreen(isArabic: ar, prefs: widget.prefs)),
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
          NavigationDestination(icon: const Icon(Icons.settings_outlined), selectedIcon: const Icon(Icons.settings), label: ar ? 'المجموعات' : 'Groups'),
        ],
      ),
    );
  }
}

class _HomeFeedTab extends StatelessWidget {
  final bool isArabic;
  final List<PostItem> posts;
  final ValueChanged<PostItem> onToggleLike;
  final ValueChanged<PostItem> onToggleSave;
  final ValueChanged<PostItem> onOpenComments;
  final VoidCallback onOpenCreate;

  const _HomeFeedTab({
    required this.isArabic,
    required this.posts,
    required this.onToggleLike,
    required this.onToggleSave,
    required this.onOpenComments,
    required this.onOpenCreate,
  });

  @override
  Widget build(BuildContext context) {
    final ar = isArabic;
    final stories = [
      (ar ? 'إضافة' : 'Add', 'قصة جديدة'),
      ('سارة', 'رحلة الشمال'),
      ('أحمد', 'إطلالة مسائية'),
      ('مريم', 'يوميات نديم'),
    ];

    return ListView(
      padding: const EdgeInsets.only(bottom: 20),
      children: [
        SizedBox(
          height: 172,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            scrollDirection: Axis.horizontal,
            itemCount: stories.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (_, i) => GestureDetector(
              onTap: i == 0 ? onOpenCreate : null,
              child: GlossSurface(
                width: 106,
                height: 152,
                borderRadius: BorderRadius.circular(14),
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CircleAvatar(
                        radius: 17,
                        backgroundColor: Colors.white,
                        child: Icon(i == 0 ? Icons.add : Icons.person, color: NadeemColors.primary, size: 19),
                      ),
                      const Spacer(),
                      Text(stories[i].$1, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
                      Text(stories[i].$2, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white70, fontSize: 11)),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        ListTile(
          leading: const CircleAvatar(backgroundColor: NadeemColors.primary, child: Icon(Icons.add_a_photo, color: Colors.white)),
          title: Text(ar ? 'نشر صورة أو فيديو بحجمه الطبيعي...' : 'Post photo or video...'),
          onTap: onOpenCreate,
        ),
        const Divider(),
        for (final p in posts) ...[
          ListTile(
            leading: const CircleAvatar(backgroundColor: NadeemColors.deep, child: Icon(Icons.person, color: Colors.white)),
            title: Text(p.author, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text('${p.timeLabel} • ${p.text}'),
          ),
          if (p.mediaType == 'image')
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: EditedPhotoPreview(imageUrl: p.mediaUrl, spec: p.photoEdit),
            )
          else if (p.mediaType == 'video')
            AspectRatio(
              aspectRatio: p.aspectRatio.clamp(0.45, 2.2),
              child: const GlossSurface(
                child: Center(child: Icon(Icons.play_circle_fill, color: Colors.white, size: 58)),
              ),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            child: Row(
              children: [
                TextButton.icon(
                  onPressed: () => onToggleLike(p),
                  icon: Icon(p.liked ? Icons.favorite : Icons.favorite_border, color: p.liked ? Colors.red : null),
                  label: Text('${p.likes}'),
                ),
                TextButton.icon(
                  onPressed: () => onOpenComments(p),
                  icon: const Icon(Icons.chat_bubble_outline),
                  label: Text('${p.comments.length}'),
                ),
                const Spacer(),
                IconButton(
                  icon: Icon(p.saved ? Icons.bookmark : Icons.bookmark_border, color: p.saved ? NadeemColors.primary : null),
                  onPressed: () => onToggleSave(p),
                ),
              ],
            ),
          ),
          const Divider(),
        ],
      ],
    );
  }
}

class _ReelsTab extends StatelessWidget {
  final bool isArabic;
  final List<ReelItem> reels;
  final ValueChanged<ReelItem> onToggleLike;
  final ValueChanged<ReelItem> onToggleSave;
  final ValueChanged<ReelItem> onOpenComments;

  const _ReelsTab({
    required this.isArabic,
    required this.reels,
    required this.onToggleLike,
    required this.onToggleSave,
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
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.play_circle_outline, size: 84, color: Colors.white),
                    const SizedBox(height: 8),
                    Text('REEL ${r.duration}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ],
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
      itemBuilder: (_, i) => ListTile(
        leading: const CircleAvatar(backgroundColor: NadeemColors.primary, child: Icon(Icons.person, color: Colors.white)),
        title: Text(contacts[i].$1, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(contacts[i].$2),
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
      ),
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

  @override
  void initState() {
    super.initState();
    _msgs = List<String>.from(widget.prefs.getStringList('nadeem_chat_${widget.peerName}') ?? ['مرحباً بك في نديم!']);
  }

  Future<void> _send() async {
    final t = _ctrl.text.trim();
    if (t.isEmpty) return;
    setState(() => _msgs.add(t));
    _ctrl.clear();
    await widget.prefs.setStringList('nadeem_chat_${widget.peerName}', _msgs);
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
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: _msgs.length,
              itemBuilder: (_, i) => Align(
                alignment: AlignmentDirectional.centerEnd,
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
                  decoration: InputDecoration(
                    hintText: ar ? 'اكتب رسالة...' : 'Type a message...',
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14),
                  ),
                ),
              ),
              IconButton(icon: const Icon(Icons.send, color: NadeemColors.primary), onPressed: _send),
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
      SystemSound.play(SystemSound.alert);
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
  final VoidCallback onOpenGroupsAndSettings;

  const _ProfileTab({
    required this.isArabic,
    required this.prefs,
    required this.savedPosts,
    required this.onOpenGroupsAndSettings,
  });

  @override
  State<_ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<_ProfileTab> {
  late String _bio;
  late String _avatarUrl;
  late String _coverUrl;
  int _mediaTab = 0;

  @override
  void initState() {
    super.initState();
    _bio = widget.prefs.getString('nadeem_bio') ?? 'الصديق ... دائماً • أحب السفر والتصوير';
    _avatarUrl = widget.prefs.getString('nadeem_avatar_url') ?? '';
    _coverUrl = widget.prefs.getString('nadeem_cover_url') ?? '';
  }

  void _editProfileDialog() {
    final bioCtrl = TextEditingController(text: _bio);
    final avCtrl = TextEditingController(text: _avatarUrl);
    final cvCtrl = TextEditingController(text: _coverUrl);
    final ar = widget.isArabic;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(ar ? 'تعديل الملف الشخصي' : 'Edit Profile'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: bioCtrl, maxLines: 2, decoration: InputDecoration(labelText: ar ? 'السيرة الذاتية' : 'Bio')),
              TextField(controller: avCtrl, decoration: InputDecoration(labelText: ar ? 'رابط صورة البروفايل' : 'Avatar URL')),
              TextField(controller: cvCtrl, decoration: InputDecoration(labelText: ar ? 'رابط صورة الغلاف' : 'Cover URL')),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(ar ? 'إلغاء' : 'Cancel')),
          FilledButton(
            onPressed: () async {
              setState(() {
                _bio = bioCtrl.text.trim();
                _avatarUrl = avCtrl.text.trim();
                _coverUrl = cvCtrl.text.trim();
              });
              await widget.prefs.setString('nadeem_bio', _bio);
              await widget.prefs.setString('nadeem_avatar_url', _avatarUrl);
              await widget.prefs.setString('nadeem_cover_url', _coverUrl);
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: Text(ar ? 'حفظ' : 'Save'),
          ),
        ],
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
            _coverUrl.isNotEmpty
                ? Image.network(_coverUrl, height: 155, width: double.infinity, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const GlossSurface(height: 155, child: SizedBox.expand()))
                : const GlossSurface(height: 155, child: SizedBox.expand()),
            Positioned(
              bottom: -44,
              child: Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(shape: BoxShape.circle, color: isDark ? NadeemColors.darkBg : Colors.white),
                child: CircleAvatar(
                  radius: 44,
                  backgroundColor: NadeemColors.primary,
                  backgroundImage: _avatarUrl.isNotEmpty ? NetworkImage(_avatarUrl) : null,
                  child: _avatarUrl.isEmpty ? const Icon(Icons.person, size: 44, color: Colors.white) : null,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 50),
        Center(child: Text(ar ? 'سارة أحمد' : 'Sara Ahmed', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold))),
        const Center(child: Text('@sara_ahmed', style: TextStyle(color: Colors.grey))),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
          child: Text(_bio, textAlign: TextAlign.center),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              Expanded(child: OutlinedButton(onPressed: _editProfileDialog, child: Text(ar ? 'تعديل الملف والسيرة' : 'Edit Profile & Bio'))),
              const SizedBox(width: 8),
              IconButton.filled(
                style: IconButton.styleFrom(backgroundColor: NadeemColors.primary),
                onPressed: widget.onOpenGroupsAndSettings,
                icon: const Icon(Icons.settings, color: Colors.white),
              ),
            ],
          ),
        ),
        Row(
          children: [
            for (final e in [
              (0, ar ? 'المحفوظات' : 'Saved'),
              (1, ar ? 'الصور' : 'Photos'),
              (2, ar ? 'المجموعات' : 'Groups'),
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
        if (_mediaTab == 0)
          widget.savedPosts.isEmpty
              ? Padding(padding: const EdgeInsets.all(20), child: Text(ar ? 'لا توجد منشورات محفوظة بعد' : 'No saved posts', textAlign: TextAlign.center))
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
            itemBuilder: (_, __) => GlossSurface(borderRadius: BorderRadius.circular(8), child: const Center(child: Icon(Icons.photo, color: Colors.white))),
          ),
      ],
    );
  }
}

class _GroupsAndSettingsTab extends StatelessWidget {
  final bool isArabic;
  final int themeIndex;
  final SharedPreferences prefs;
  final List<PostItem> savedPosts;
  final List<ReelItem> savedReels;
  final ValueChanged<bool> onLanguageChanged;
  final ValueChanged<int> onThemeChanged;
  final VoidCallback onLogout;

  const _GroupsAndSettingsTab({
    required this.isArabic,
    required this.themeIndex,
    required this.prefs,
    required this.savedPosts,
    required this.savedReels,
    required this.onLanguageChanged,
    required this.onThemeChanged,
    required this.onLogout,
  });

  Widget _box(BuildContext context, {required String title, required IconData icon, required List<Widget> children}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: isDark ? NadeemColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: NadeemColors.primary.withOpacity(0.28)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GlossSurface(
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
    final ar = isArabic;
    final groups = [
      (ar ? 'محبو السفر' : 'Travel Lovers', '125K'),
      (ar ? 'التقنية والبرمجة' : 'Tech & Code', '98K'),
      (ar ? 'الصور والفنون' : 'Photo & Art', '76K'),
    ];

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        _box(
          context,
          title: ar ? 'المجموعات' : 'Groups',
          icon: Icons.groups,
          children: [
            for (final g in groups) ...[
              ListTile(
                leading: const CircleAvatar(backgroundColor: NadeemColors.primary, child: Icon(Icons.groups, color: Colors.white)),
                title: Text(g.$1),
                subtitle: Text('${g.$2} ${ar ? 'عضو' : 'members'}'),
                trailing: TextButton(onPressed: () {}, child: Text(ar ? 'انضمام' : 'Join')),
              ),
              const Divider(),
            ],
          ],
        ),
        _box(
          context,
          title: ar ? 'المحفوظات (المنشورات والفيديو)' : 'Saved Posts & Reels',
          icon: Icons.bookmarks,
          children: [
            ListTile(title: Text(ar ? 'المنشورات المحفوظة' : 'Saved Posts'), trailing: Text('${savedPosts.length}')),
            const Divider(),
            ListTile(title: Text(ar ? 'مقاطع الفيديو المحفوظة' : 'Saved Reels'), trailing: Text('${savedReels.length}')),
          ],
        ),
        _box(
          context,
          title: ar ? 'الإعدادات' : 'Settings',
          icon: Icons.settings,
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: SegmentedButton<int>(
                segments: [
                  ButtonSegment(value: 0, label: Text(ar ? 'تلقائي' : 'Auto')),
                  ButtonSegment(value: 1, label: Text(ar ? 'فاتح' : 'Light')),
                  ButtonSegment(value: 2, label: Text(ar ? 'داكن' : 'Dark')),
                ],
                selected: {themeIndex},
                onSelectionChanged: (s) => onThemeChanged(s.first),
              ),
            ),
            SwitchListTile(value: ar, onChanged: onLanguageChanged, title: Text(ar ? 'اللغة العربية (RTL)' : 'Arabic (RTL)')),
            ListTile(
              leading: const Icon(Icons.notifications_active, color: NadeemColors.primary),
              title: Text(ar ? 'الإشعارات والنغمات' : 'Notifications & Ringtones'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => _NotificationsAndRingtonesScreen(isArabic: ar, prefs: prefs))),
            ),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: Text(ar ? 'تسجيل الخروج' : 'Sign Out', style: const TextStyle(color: Colors.red)),
              onTap: onLogout,
            ),
          ],
        ),
        _box(
          context,
          title: ar ? 'الخصوصية' : 'Privacy',
          icon: Icons.shield_outlined,
          children: [
            _SwitchPref(prefs: prefs, k: 'priv_online', label: ar ? 'إظهار حالة الاتصال' : 'Online status', def: true),
            const Divider(),
            _SwitchPref(prefs: prefs, k: 'priv_read', label: ar ? 'إيصالات قراءة الرسائل' : 'Read receipts', def: true),
          ],
        ),
        _box(
          context,
          title: ar ? 'الأمان' : 'Security',
          icon: Icons.lock_outline,
          children: [
            _SwitchPref(prefs: prefs, k: 'sec_2fa', label: ar ? 'المصادقة الثنائية' : 'Two-factor auth', def: true),
            const Divider(),
            _SwitchPref(prefs: prefs, k: 'sec_alerts', label: ar ? 'تنبيهات تسجيل الدخول' : 'Login alerts', def: true),
          ],
        ),
      ],
    );
  }
}

class _SwitchPref extends StatefulWidget {
  final SharedPreferences prefs;
  final String k;
  final String label;
  final bool def;
  const _SwitchPref({required this.prefs, required this.k, required this.label, required this.def});

  @override
  State<_SwitchPref> createState() => _SwitchPrefState();
}

class _SwitchPrefState extends State<_SwitchPref> {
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

class _NotificationsAndRingtonesScreen extends StatefulWidget {
  final bool isArabic;
  final SharedPreferences prefs;
  const _NotificationsAndRingtonesScreen({required this.isArabic, required this.prefs});

  @override
  State<_NotificationsAndRingtonesScreen> createState() => _NotificationsAndRingtonesScreenState();
}

class _NotificationsAndRingtonesScreenState extends State<_NotificationsAndRingtonesScreen> {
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
      SystemSound.play(SystemSound.alert);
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
          _SwitchPref(prefs: widget.prefs, k: 'n_posts', label: ar ? 'إشعارات المنشورات' : 'Post alerts', def: true),
          const Divider(),
          _SwitchPref(prefs: widget.prefs, k: 'n_msgs', label: ar ? 'إشعارات الرسائل' : 'Message alerts', def: true),
          const Divider(),
          _SwitchPref(prefs: widget.prefs, k: 'n_calls', label: ar ? 'إشعارات المكالمات' : 'Call alerts', def: true),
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
