import 'dart:async';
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
      final themeIndex = prefs.getInt('nadeem_theme_mode') ?? 0;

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
  bool _loggedIn = false;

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

  @override
  Widget build(BuildContext context) {
    final lightScheme = ColorScheme.fromSeed(
      seedColor: NadeemColors.primary,
      primary: NadeemColors.primary,
      secondary: NadeemColors.glow,
      surface: NadeemColors.lightBg,
      brightness: Brightness.light,
    );

    final darkScheme = ColorScheme.fromSeed(
      seedColor: NadeemColors.primary,
      primary: NadeemColors.glow,
      secondary: NadeemColors.sky,
      surface: NadeemColors.darkBg,
      brightness: Brightness.dark,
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
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: darkScheme,
        scaffoldBackgroundColor: NadeemColors.darkBg,
      ),
      home: _loggedIn
          ? NadeemShell(
              isArabic: _isArabic,
              themeIndex: _themeIndex,
              prefs: widget.prefs,
              onLanguageChanged: _setLanguage,
              onThemeChanged: _setTheme,
              onLogout: () => setState(() => _loggedIn = false),
            )
          : AuthScreen(
              isArabic: _isArabic,
              onToggleLang: () => _setLanguage(!_isArabic),
              onAuthenticated: () => setState(() => _loggedIn = true),
            ),
    );
  }
}

class AuthScreen extends StatefulWidget {
  final bool isArabic;
  final VoidCallback onToggleLang;
  final VoidCallback onAuthenticated;

  const AuthScreen({
    super.key,
    required this.isArabic,
    required this.onToggleLang,
    required this.onAuthenticated,
  });

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool _isRegister = false;
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _firstCtrl = TextEditingController();
  final _lastCtrl = TextEditingController();
  final _userCtrl = TextEditingController();
  String _gender = 'male';

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _firstCtrl.dispose();
    _lastCtrl.dispose();
    _userCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ar = widget.isArabic;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: NadeemColors.primary,
        foregroundColor: Colors.white,
        title: Text(ar ? 'NADEEM • نديم' : 'NADEEM'),
        actions: [
          TextButton(
            onPressed: widget.onToggleLang,
            child: Text(
              ar ? 'EN' : 'العربية',
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [NadeemColors.deep, NadeemColors.primary, NadeemColors.glow],
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  const Icon(Icons.groups_rounded, size: 56, color: Colors.white),
                  const SizedBox(height: 8),
                  Text(
                    ar ? 'مرحباً بك في نديم' : 'Welcome to NADEEM',
                    style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    ar ? 'الصديق ... دائماً' : 'The friend ... always',
                    style: const TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            if (_isRegister) ...[
              TextField(
                controller: _firstCtrl,
                decoration: InputDecoration(
                  labelText: ar ? 'الاسم الأول' : 'First name',
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _lastCtrl,
                decoration: InputDecoration(
                  labelText: ar ? 'الكنية / اسم العائلة' : 'Last name',
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _userCtrl,
                decoration: InputDecoration(
                  labelText: ar ? 'اسم المستخدم' : 'Username',
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
            ],
            TextField(
              controller: _emailCtrl,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(
                labelText: ar ? 'البريد الإلكتروني' : 'Email',
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _passCtrl,
              obscureText: true,
              decoration: InputDecoration(
                labelText: ar ? 'كلمة المرور' : 'Password',
                border: const OutlineInputBorder(),
              ),
            ),
            if (_isRegister) ...[
              const SizedBox(height: 12),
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
            ],
            const SizedBox(height: 16),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: NadeemColors.primary,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              onPressed: widget.onAuthenticated,
              child: Text(
                _isRegister
                    ? (ar ? 'إنشاء حساب جديد' : 'Create Account')
                    : (ar ? 'تسجيل الدخول' : 'Sign In'),
              ),
            ),
            TextButton(
              onPressed: () => setState(() => _isRegister = !_isRegister),
              child: Text(
                _isRegister
                    ? (ar ? 'لديك حساب بالفعل؟ تسجيل الدخول' : 'Already have an account? Sign in')
                    : (ar ? 'ليس لديك حساب؟ إنشاء حساب جديد' : 'New to NADEEM? Create account'),
              ),
            ),
          ],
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
  final VoidCallback onLogout;

  const NadeemShell({
    super.key,
    required this.isArabic,
    required this.themeIndex,
    required this.prefs,
    required this.onLanguageChanged,
    required this.onThemeChanged,
    required this.onLogout,
  });

  @override
  State<NadeemShell> createState() => _NadeemShellState();
}

class _NadeemShellState extends State<NadeemShell> {
  int _index = 0;
  final List<_PostItem> _posts = [
    _PostItem(
      author: 'أحمد محمد',
      handle: '@ahmed123',
      time: 'منذ ساعتين',
      text: 'صباح الخير مع أصدقاء نديم؛ بداية نظيفة ومستقرة للتطبيق.',
      likes: 245,
      comments: 38,
    ),
    _PostItem(
      author: 'سارة أحمد',
      handle: '@sara_ahmed',
      time: 'منذ 4 ساعات',
      text: 'مجتمعات التقنية والتصميم هنا منظمة وسريعة.',
      likes: 126,
      comments: 19,
    ),
  ];

  void _openCreatePost() {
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
            Text(
              ar ? 'إنشاء منشور جديد' : 'Create Post',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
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
              onPressed: () {
                final text = ctrl.text.trim();
                if (text.isEmpty) return;
                setState(() {
                  _posts.insert(
                    0,
                    _PostItem(
                      author: ar ? 'مستخدم نديم' : 'NADEEM User',
                      handle: '@nadeem_user',
                      time: ar ? 'الآن' : 'Just now',
                      text: text,
                      likes: 0,
                      comments: 0,
                    ),
                  );
                });
                Navigator.pop(ctx);
              },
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
      _FeedTab(
        isArabic: ar,
        posts: _posts,
        onToggleLike: (i) => setState(() {
          final p = _posts[i];
          p.liked = !p.liked;
          p.likes += p.liked ? 1 : -1;
        }),
      ),
      _DiscoverTab(isArabic: ar),
      _ChatsTab(isArabic: ar),
      _SettingsTab(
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
        backgroundColor: NadeemColors.primary,
        foregroundColor: Colors.white,
        title: const Text('NADEEM'),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => _NotificationsPage(isArabic: ar)),
            ),
          ),
        ],
      ),
      body: pages[_index],
      floatingActionButton: FloatingActionButton(
        backgroundColor: NadeemColors.primary,
        foregroundColor: Colors.white,
        onPressed: _openCreatePost,
        child: const Icon(Icons.add),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            label: ar ? 'الرئيسية' : 'Home',
          ),
          NavigationDestination(
            icon: const Icon(Icons.explore_outlined),
            label: ar ? 'اكتشف' : 'Discover',
          ),
          NavigationDestination(
            icon: const Icon(Icons.chat_bubble_outline),
            label: ar ? 'المحادثات' : 'Chats',
          ),
          NavigationDestination(
            icon: const Icon(Icons.settings_outlined),
            label: ar ? 'الإعدادات' : 'Settings',
          ),
        ],
      ),
    );
  }
}

class _PostItem {
  final String author;
  final String handle;
  final String time;
  final String text;
  int likes;
  final int comments;
  bool liked = false;

  _PostItem({
    required this.author,
    required this.handle,
    required this.time,
    required this.text,
    required this.likes,
    required this.comments,
  });
}

class _FeedTab extends StatelessWidget {
  final bool isArabic;
  final List<_PostItem> posts;
  final ValueChanged<int> onToggleLike;

  const _FeedTab({
    required this.isArabic,
    required this.posts,
    required this.onToggleLike,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(12),
      itemCount: posts.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, i) {
        final p = posts[i];
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: NadeemColors.primary,
                      child: Text(
                        p.author[0],
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(p.author, style: const TextStyle(fontWeight: FontWeight.bold)),
                          Text('${p.handle} • ${p.time}', style: Theme.of(context).textTheme.bodySmall),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(p.text),
                const SizedBox(height: 10),
                Row(
                  children: [
                    IconButton(
                      icon: Icon(
                        p.liked ? Icons.favorite : Icons.favorite_border,
                        color: p.liked ? Colors.red : null,
                      ),
                      onPressed: () => onToggleLike(i),
                    ),
                    Text('${p.likes}'),
                    const SizedBox(width: 16),
                    const Icon(Icons.chat_bubble_outline, size: 20),
                    const SizedBox(width: 6),
                    Text('${p.comments}'),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _DiscoverTab extends StatelessWidget {
  final bool isArabic;
  const _DiscoverTab({required this.isArabic});

  @override
  Widget build(BuildContext context) {
    final communities = isArabic
        ? ['عشاق التقنية', 'التصميم والواجهات', 'أصدقاء السفر', 'المطورون العرب']
        : ['Tech Lovers', 'UI/UX Craft', 'Travel Friends', 'Arab Devs'];
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: communities.length,
      itemBuilder: (context, i) => Card(
        child: ListTile(
          leading: const CircleAvatar(
            backgroundColor: NadeemColors.deep,
            child: Icon(Icons.groups, color: Colors.white),
          ),
          title: Text(communities[i]),
          subtitle: Text(isArabic ? 'مجتمع نشط' : 'Active community'),
          trailing: OutlinedButton(
            onPressed: () {},
            child: Text(isArabic ? 'انضمام' : 'Join'),
          ),
        ),
      ),
    );
  }
}

class _ChatsTab extends StatelessWidget {
  final bool isArabic;
  const _ChatsTab({required this.isArabic});

  @override
  Widget build(BuildContext context) {
    final chats = [
      ('سارة أحمد', isArabic ? 'مرحباً! كيف حالك؟' : 'Hi! How are you?'),
      ('محمد علي', isArabic ? 'هل نلتقي اليوم؟' : 'Meeting today?'),
    ];
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: chats.length,
      itemBuilder: (context, i) => Card(
        child: ListTile(
          leading: CircleAvatar(
            backgroundColor: NadeemColors.primary,
            child: Text(chats[i].$1[0], style: const TextStyle(color: Colors.white)),
          ),
          title: Text(chats[i].$1),
          subtitle: Text(chats[i].$2),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => _ChatRoomPage(name: chats[i].$1, isArabic: isArabic),
            ),
          ),
        ),
      ),
    );
  }
}

class _ChatRoomPage extends StatefulWidget {
  final String name;
  final bool isArabic;
  const _ChatRoomPage({required this.name, required this.isArabic});

  @override
  State<_ChatRoomPage> createState() => _ChatRoomPageState();
}

class _ChatRoomPageState extends State<_ChatRoomPage> {
  final _ctrl = TextEditingController();
  final List<String> _messages = ['أهلاً بك في نديم'];

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: NadeemColors.primary,
        foregroundColor: Colors.white,
        title: Text(widget.name),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: _messages.length,
              itemBuilder: (_, i) => Align(
                alignment: AlignmentDirectional.centerEnd,
                child: Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: NadeemColors.primary,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    _messages[i],
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _ctrl,
                      decoration: InputDecoration(
                        hintText: widget.isArabic ? 'اكتب رسالة...' : 'Type a message...',
                        border: const OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    style: IconButton.styleFrom(backgroundColor: NadeemColors.primary),
                    icon: const Icon(Icons.send),
                    onPressed: () {
                      final t = _ctrl.text.trim();
                      if (t.isEmpty) return;
                      setState(() => _messages.add(t));
                      _ctrl.clear();
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NotificationsPage extends StatelessWidget {
  final bool isArabic;
  const _NotificationsPage({required this.isArabic});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: NadeemColors.primary,
        foregroundColor: Colors.white,
        title: Text(isArabic ? 'الإشعارات' : 'Notifications'),
      ),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.favorite, color: NadeemColors.primary),
            title: Text(isArabic ? 'أعجب أحمد بمنشورك' : 'Ahmed liked your post'),
          ),
          ListTile(
            leading: const Icon(Icons.chat, color: NadeemColors.primary),
            title: Text(isArabic ? 'رسالة جديدة من سارة' : 'New message from Sara'),
          ),
        ],
      ),
    );
  }
}

class _SettingsTab extends StatefulWidget {
  final bool isArabic;
  final int themeIndex;
  final SharedPreferences prefs;
  final ValueChanged<bool> onLanguageChanged;
  final ValueChanged<int> onThemeChanged;
  final VoidCallback onLogout;

  const _SettingsTab({
    required this.isArabic,
    required this.themeIndex,
    required this.prefs,
    required this.onLanguageChanged,
    required this.onThemeChanged,
    required this.onLogout,
  });

  @override
  State<_SettingsTab> createState() => _SettingsTabState();
}

class _SettingsTabState extends State<_SettingsTab> {
  late bool _privateAccount;
  late bool _twoFactor;

  @override
  void initState() {
    super.initState();
    _privateAccount = widget.prefs.getBool('nadeem_private') ?? false;
    _twoFactor = widget.prefs.getBool('nadeem_2fa') ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final ar = widget.isArabic;
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        ListTile(
          title: Text(ar ? 'اللغة' : 'Language'),
          subtitle: Text(ar ? 'العربية' : 'English'),
          trailing: Switch(value: ar, onChanged: widget.onLanguageChanged),
        ),
        ListTile(
          title: Text(ar ? 'المظهر' : 'Theme'),
          subtitle: Text(
            widget.themeIndex == 0
                ? (ar ? 'تلقائي' : 'System')
                : widget.themeIndex == 1
                    ? (ar ? 'فاتح' : 'Light')
                    : (ar ? 'داكن' : 'Dark'),
          ),
          trailing: SegmentedButton<int>(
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
          title: Text(ar ? 'خصوصية الحساب' : 'Private Account'),
          value: _privateAccount,
          onChanged: (v) async {
            setState(() => _privateAccount = v);
            await widget.prefs.setBool('nadeem_private', v);
          },
        ),
        SwitchListTile(
          title: Text(ar ? 'المصادقة الثنائية' : 'Two-Factor Auth'),
          value: _twoFactor,
          onChanged: (v) async {
            setState(() => _twoFactor = v);
            await widget.prefs.setBool('nadeem_2fa', v);
          },
        ),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: widget.onLogout,
          icon: const Icon(Icons.logout),
          label: Text(ar ? 'تسجيل الخروج' : 'Sign Out'),
        ),
      ],
    );
  }
}
