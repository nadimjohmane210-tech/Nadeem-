
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/post_model.dart';

class FeedService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<List<PostModel>> fetchPosts({int limit = 30}) async {
    try {
      final snapshot = await _db
          .collection('posts')
          .orderBy('created_at', descending: true)
          .limit(limit)
          .get();

      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;

        return PostModel.fromMap(data);
      }).toList();
    } catch (e) {
      return _fallbackPosts();
    }
  }

  Future<void> createPost({
    required String content,
    String? mediaUrl,
    String mediaType = 'none',
  }) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('يجب تسجيل الدخول أولاً');
    }

    await _db.collection('posts').add({
      'author_id': user.uid,
      'content': content.trim(),
      'media_url': mediaUrl,
      'media_type': mediaType,
      'likes_count': 0,
      'comments_count': 0,
      'reposts_count': 0,
      'created_at': FieldValue.serverTimestamp(),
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
      createdAt: DateTime.now().subtract(
        const Duration(minutes: 18),
      ),
    ),
  ];
}
