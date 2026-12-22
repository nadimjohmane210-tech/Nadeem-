import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/post_model.dart';

class FeedService {
  SupabaseClient? get _client {
    try {
      return Supabase.instance.client;
    } catch (_) {
      return null;
    }
  }

  Future<List<PostModel>> fetchPosts({int limit = 30}) async {
    final client = _client;
    if (client == null) return _fallbackPosts();

    try {
      final rows = await client
          .from('posts')
          .select('*, profiles(username, full_name)')
          .order('created_at', ascending: false)
          .limit(limit);

      return (rows as List)
          .map((e) => PostModel.fromMap(Map<String, dynamic>.from(e as Map)))
          .toList();
    } catch (_) {
      return _fallbackPosts();
    }
  }

  Future<void> createPost({
    required String content,
    String? mediaUrl,
    String mediaType = 'none',
  }) async {
    final client = _client;
    if (client == null) {
      throw StateError('Supabase غير مهيأ بعد. أضف مفاتيح البناء السحابي.');
    }

    final uid = client.auth.currentUser?.id;
    if (uid == null) {
      throw StateError('يجب تسجيل الدخول لنشر منشور.');
    }

    await client.from('posts').insert({
      'author_id': uid,
      'content': content.trim(),
      'media_url': mediaUrl,
      'media_type': mediaType,
    });
  }

  List<PostModel> _fallbackPosts() => [
        PostModel(
          id: 'demo-1',
          authorId: 'demo-u1',
          authorName: 'نديم الرسمي',
          authorHandle: '@nadeem',
          content:
              'أهلاً بكم في NADEEM — مساحة تواصل اجتماعي بهوية فيروزية ودعم كامل للعربية والإنجليزية.',
          likesCount: 24,
          commentsCount: 6,
          repostsCount: 3,
          createdAt: DateTime.now().subtract(const Duration(minutes: 18)),
        ),
      ];
}
