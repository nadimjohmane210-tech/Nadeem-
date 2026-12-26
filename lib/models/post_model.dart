
class PostModel {
  final String id;
  final String authorId;
  final String authorName;
  final String authorHandle;
  final String content;
  final String? mediaUrl;
  final String mediaType;
  final int likesCount;
  final int commentsCount;
  final int repostsCount;
  final bool isLiked;
  final bool isBookmarked;
  final DateTime createdAt;

  const PostModel({
    required this.id,
    required this.authorId,
    required this.authorName,
    required this.authorHandle,
    required this.content,
    this.mediaUrl,
    this.mediaType = 'none',
    this.likesCount = 0,
    this.commentsCount = 0,
    this.repostsCount = 0,
    this.isLiked = false,
    this.isBookmarked = false,
    required this.createdAt,
  });

  factory PostModel.fromMap(Map<String, dynamic> map) {
    final timestamp = map['created_at'];

    DateTime date;
    if (timestamp is DateTime) {
      date = timestamp;
    } else if (timestamp != null &&
        timestamp.runtimeType.toString().contains('Timestamp')) {
      date = timestamp.toDate();
    } else {
      date = DateTime.tryParse(timestamp?.toString() ?? '') ??
          DateTime.now();
    }

    return PostModel(
      id: map['id']?.toString() ?? '',
      authorId: map['author_id']?.toString() ?? '',
      authorName: map['author_name']?.toString() ?? 'مستخدم نديم',
      authorHandle: map['author_handle']?.toString() ?? '@nadeem',
      content: map['content']?.toString() ?? '',
      mediaUrl: map['media_url']?.toString(),
      mediaType: map['media_type']?.toString() ?? 'none',
      likesCount: (map['likes_count'] as num?)?.toInt() ?? 0,
      commentsCount: (map['comments_count'] as num?)?.toInt() ?? 0,
      repostsCount: (map['reposts_count'] as num?)?.toInt() ?? 0,
      isLiked: map['is_liked'] == true,
      isBookmarked: map['is_bookmarked'] == true,
      createdAt: date,
    );
  }

  PostModel copyWith({
    int? likesCount,
    int? commentsCount,
    int? repostsCount,
    bool? isLiked,
    bool? isBookmarked,
  }) {
    return PostModel(
      id: id,
      authorId: authorId,
      authorName: authorName,
      authorHandle: authorHandle,
      content: content,
      mediaUrl: mediaUrl,
      mediaType: mediaType,
      likesCount: likesCount ?? this.likesCount,
      commentsCount: commentsCount ?? this.commentsCount,
      repostsCount: repostsCount ?? this.repostsCount,
      isLiked: isLiked ?? this.isLiked,
      isBookmarked: isBookmarked ?? this.isBookmarked,
      createdAt: createdAt,
    );
  }
}
