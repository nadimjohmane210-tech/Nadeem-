import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/providers/app_settings_provider.dart';
import '../../../services/sound_service.dart';

class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({super.key});

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final _chats = [
    ('سارة المنصور', 'Sara Al-Mansoor', 'وصلني تحديث التصميم الجديد', 2, true),
    ('أحمد كريم', 'Ahmed Karim', 'هل نرفع نسخة APK اليوم؟', 1, true),
    ('فريق نديم', 'Nadeem Team', 'تمت مراجعة صلاحيات قاعدة البيانات', 1, false),
  ];

  @override
  Widget build(BuildContext context) {
    final isAr = ref.watch(appSettingsProvider).locale.languageCode == 'ar';

    return Scaffold(
      appBar: AppBar(
        title: Text(isAr ? 'الدردشة' : 'Chat'),
        flexibleSpace: Container(
          decoration: const BoxDecoration(gradient: AppColors.headerGradient),
        ),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(14),
        itemCount: _chats.length,
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (context, i) {
          final chat = _chats[i];
          return Card(
            child: ListTile(
              onTap: () {
                SoundService.playMessage();
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => _ConversationPage(
                      name: isAr ? chat.$1 : chat.$2,
                      isArabic: isAr,
                    ),
                  ),
                );
              },
              leading: Stack(
                children: [
                  CircleAvatar(
                    backgroundColor: AppColors.tealPrimary,
                    child: Text(
                      (isAr ? chat.$1 : chat.$2).characters.first,
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                  if (chat.$5)
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        width: 11,
                        height: 11,
                        decoration: BoxDecoration(
                          color: Colors.green,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                      ),
                    ),
                ],
              ),
              title: Text(
                isAr ? chat.$1 : chat.$2,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text(chat.$3, maxLines: 1, overflow: TextOverflow.ellipsis),
              trailing: chat.$4 > 0
                  ? CircleAvatar(
                      radius: 12,
                      backgroundColor: AppColors.charOrange,
                      child: Text(
                        '${chat.$4}',
                        style: const TextStyle(color: Colors.white, fontSize: 11),
                      ),
                    )
                  : null,
            ),
          );
        },
      ),
    );
  }
}

class _ConversationPage extends StatefulWidget {
  final String name;
  final bool isArabic;

  const _ConversationPage({required this.name, required this.isArabic});

  @override
  State<_ConversationPage> createState() => _ConversationPageState();
}

class _ConversationPageState extends State<_ConversationPage> {
  final _ctrl = TextEditingController();
  final List<(String text, bool me)> _messages = [
    ('أهلاً بك في نديم، كيف يمكنني مساعدتك؟', false),
  ];

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _send() {
    final text = _ctrl.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _messages.add((text, true));
      _ctrl.clear();
    });
    SoundService.playMessage();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.name),
        flexibleSpace: Container(
          decoration: const BoxDecoration(gradient: AppColors.headerGradient),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.call_rounded),
            onPressed: SoundService.playCallFeedback,
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(14),
              itemCount: _messages.length,
              itemBuilder: (context, i) {
                final msg = _messages[i];
                return Align(
                  alignment:
                      msg.$2 ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: msg.$2
                          ? AppColors.tealPrimary
                          : AppColors.tealPrimary.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      msg.$1,
                      style: TextStyle(
                        color: msg.$2 ? Colors.white : null,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 12, 12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _ctrl,
                      decoration: InputDecoration(
                        hintText: widget.isArabic
                            ? 'اكتب رسالة...'
                            : 'Type a message...',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  CircleAvatar(
                    backgroundColor: AppColors.tealPrimary,
                    child: IconButton(
                      icon: const Icon(Icons.send_rounded, color: Colors.white),
                      onPressed: _send,
                    ),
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
