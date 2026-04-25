import 'dart:convert';

import 'package:flutter_quill/quill_delta.dart';

import 'category.dart';
import 'tag.dart';

class Post {
  const Post({
    required this.id,
    this.title,
    required this.content,
    this.categoryId,
    required this.pinned,
    required this.createdAt,
    required this.updatedAt,
  });

  final int id;
  final String? title;
  /// Quill [Delta] JSON: `jsonEncode(delta.toJson())` list.
  final String content;
  final int? categoryId;
  final bool pinned;
  final DateTime createdAt;
  final DateTime updatedAt;

  factory Post.fromMap(Map<String, Object?> m) {
    return Post(
      id: m['id']! as int,
      title: m['title'] as String?,
      content: m['content']! as String,
      categoryId: m['category_id'] as int?,
      pinned: ((m['pinned'] as int?) ?? 0) == 1,
      createdAt: DateTime.parse(m['created_at']! as String),
      updatedAt: DateTime.parse(m['updated_at']! as String),
    );
  }
}

class PostListItem {
  const PostListItem({
    required this.post,
    this.category,
    this.tags = const [],
    this.firstImagePath,
  });

  final Post post;
  final Category? category;
  final List<Tag> tags;
  final String? firstImagePath;
}

class PostImage {
  const PostImage({
    required this.id,
    required this.postId,
    required this.imagePath,
  });

  final int id;
  final int postId;
  final String imagePath;

  factory PostImage.fromMap(Map<String, Object?> m) {
    return PostImage(
      id: m['id']! as int,
      postId: m['post_id']! as int,
      imagePath: m['image_path']! as String,
    );
  }
}

/// First-run empty Quill body for new posts.
String defaultQuillContentJson() {
  final delta = Delta()..insert('\n');
  return jsonEncode(delta.toJson());
}

String sampleWelcomeContentJson() {
  return 'Welcome to Quillio. This app is offline-first. Tap + to add a new message.';
}
