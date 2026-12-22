import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/providers/app_settings_provider.dart';
import '../../../models/post_model.dart';
import '../../../services/feed_service.dart';
import '../../../services/sound_service.dart';

class HomeScreen extends ConsumerStatefulWidget {
  final VoidCallback onOpenNotifications;
  final VoidCallback onOpenSearch;

  const HomeScreen({
    super.key,
    required this.onOpenNotifications,
    required this.onOpenSearch,
  });

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _feedService = FeedService();
  List<PostModel> _posts = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadPosts();
  }

  Future<void> _loadPosts() async {
    try {
      if (mounted) setState(() => _loading = true);
      final items = await _feedService.fetchPosts();
      if (mounted) {
        setState(() {
          _posts = items;
          _loading = false;
        });
      }
    } catch (error, stackTrace) {
      debugPrint('NADEEM feed load error: $error');
      debugPrintStack(stackTrace: stackTrace);
      if (mounted) setState(() => _loading = false);
    }
  }

  void _toggleLike(int index) {
    final post = _posts[index];
    final nextLiked = !post.isLiked;
    setState(() {
      _posts[index] = post.copyWith(
        isLiked: nextLiked,
        likesCount: post.likesCount + (nextLiked ? 1 : -1),
      );
    });
    if (nextLiked) SoundService.playMessage();
  }

  void _toggleBookmark(int index) {
    final post = _posts[index];
    setState(() {
      _posts[index] = post.copyWith(isBookmarked: !post.isBookmarked);
    });
  }

  @override
  Widget build(BuildContext context) {
    final isAr = ref.watch(appSettingsProvider).locale.languageCode == 'ar';

    return Scaffold(
      appBar: AppBar(
        title: const Text('NADEEM', style: TextStyle(fontWeight: FontWeight.w800)),
        flexibleSpace: Container(
          decoration: const BoxDecoration(gradient: AppColors.headerGradient),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search_rounded),
            onPressed: widget.onOpenSearch,
          ),
          IconButton(
            icon: const Icon(Icons.notifications_rounded),
            onPressed: widget.onOpenNotifications,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadPosts,
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : ListView.separated(
                padding: const EdgeInsets.all(14),
                itemCount: _posts.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, i) {
                  final post = _posts[i];
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                backgroundColor: AppColors.tealPrimary,
                                child: Text(
                                  post.authorName.characters.first,
                                  style: const TextStyle(color: Colors.white),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      post.authorName,
                                      style: const TextStyle(fontWeight: FontWeight.w700),
                                    ),
                                    Text(
                                      post.authorHandle,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: AppColors.lightMuted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                icon: Icon(
                                  post.isBookmarked
                                      ? Icons.bookmark_rounded
                                      : Icons.bookmark_border_rounded,
                                  color: post.isBookmarked
                                      ? AppColors.tealPrimary
                                      : null,
                                ),
                                onPressed: () => _toggleBookmark(i),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(post.content, style: const TextStyle(height: 1.5)),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              _ActionBtn(
                                icon: post.isLiked
                                    ? Icons.favorite_rounded
                                    : Icons.favorite_border_rounded,
                                label: '${post.likesCount}',
                                color: post.isLiked ? AppColors.charOrange : null,
                                onTap: () => _toggleLike(i),
                              ),
                              _ActionBtn(
                                icon: Icons.chat_bubble_outline_rounded,
                                label: '${post.commentsCount}',
                                onTap: () {},
                              ),
                              _ActionBtn(
                                icon: Icons.repeat_rounded,
                                label: '${post.repostsCount}',
                                onTap: () {},
                              ),
                              Text(
                                isAr ? 'الآن' : 'Now',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.lightMuted,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}

class _ActionBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color? color;
  final VoidCallback onTap;

  const _ActionBtn({
    required this.icon,
    required this.label,
    this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppColors.lightMuted;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        child: Row(
          children: [
            Icon(icon, size: 19, color: c),
            const SizedBox(width: 4),
            Text(label, style: TextStyle(fontSize: 12, color: c)),
          ],
        ),
      ),
    );
  }
}
