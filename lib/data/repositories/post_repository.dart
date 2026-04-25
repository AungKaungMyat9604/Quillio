import 'package:sqflite/sqflite.dart';

import '../../core/utils/image_storage.dart';
import '../database/database_helper.dart';
import '../models/category.dart';
import '../models/post.dart';
import '../models/tag.dart';

class PostRepository {
  PostRepository(this._db);

  final DatabaseHelper _db;

  Future<List<PostListItem>> listPosts({
    String? searchQuery,
    int? categoryId,
    int? tagId,
  }) async {
    final db = await _db.database;
    final q = searchQuery?.trim();
    final hasQ = q != null && q.isNotEmpty;
    final like = hasQ ? '%$q%' : null;

    var where = '1=1';
    final args = <Object?>[];

    if (categoryId != null) {
      where += ' AND p.category_id = ?';
      args.add(categoryId);
    }
    if (tagId != null) {
      where += ' AND EXISTS (SELECT 1 FROM post_tags pt2 WHERE pt2.post_id = p.id AND pt2.tag_id = ?)';
      args.add(tagId);
    }
    if (hasQ && like != null) {
      where += '''
 AND (
   p.title LIKE ?
   OR p.content LIKE ?
   OR EXISTS (SELECT 1 FROM categories c WHERE c.id = p.category_id AND c.name LIKE ?)
   OR EXISTS (
     SELECT 1 FROM post_tags pt3
     JOIN tags t ON t.id = pt3.tag_id
     WHERE pt3.post_id = p.id AND t.name LIKE ?
   )
 )''';
      args.addAll([like, like, like, like]);
    }

    final sql = '''
      SELECT
        p.*,
        (
          SELECT i.image_path
          FROM images i
          WHERE i.post_id = p.id
          ORDER BY i.id ASC
          LIMIT 1
        ) AS first_image_path
      FROM posts p
      WHERE $where
      ORDER BY p.pinned DESC, p.updated_at DESC
      ''';
    final rows = await db.rawQuery(sql, args);

    final result = <PostListItem>[];
    for (final m in rows) {
      final post = Post.fromMap(m);
      final cat = post.categoryId != null
          ? await _categoryById(db, post.categoryId!)
          : null;
      final tags = await _tagsForPost(db, post.id);
      final firstImagePath = m['first_image_path'] as String?;
      result.add(
        PostListItem(
          post: post,
          category: cat,
          tags: tags,
          firstImagePath: firstImagePath,
        ),
      );
    }
    return result;
  }

  Future<Category?> _categoryById(Database db, int id) async {
    final r = await db.query('categories', where: 'id = ?', whereArgs: [id]);
    if (r.isEmpty) return null;
    return Category.fromMap(r.first);
  }

  Future<List<Tag>> _tagsForPost(Database db, int postId) async {
    final rows = await db.rawQuery(
      '''
      SELECT t.* FROM tags t
      INNER JOIN post_tags pt ON pt.tag_id = t.id
      WHERE pt.post_id = ?
      ORDER BY t.name
      ''',
      [postId],
    );
    return rows.map(Tag.fromMap).toList();
  }

  Future<PostListItem?> getPostWithDetails(int id) async {
    final db = await _db.database;
    final rows = await db.query('posts', where: 'id = ?', whereArgs: [id]);
    if (rows.isEmpty) return null;
    final post = Post.fromMap(rows.first);
    final cat = post.categoryId != null
        ? await _categoryById(db, post.categoryId!)
        : null;
    final tags = await _tagsForPost(db, post.id);
    return PostListItem(post: post, category: cat, tags: tags);
  }

  Future<List<PostImage>> getImagesForPost(int postId) async {
    final db = await _db.database;
    final rows = await db.query(
      'images',
      where: 'post_id = ?',
      whereArgs: [postId],
      orderBy: 'id ASC',
    );
    return rows.map(PostImage.fromMap).toList();
  }

  Future<int> createPost({
    String? title,
    required String contentJson,
    int? categoryId,
    List<int> tagIds = const [],
    List<String> newImagePaths = const [],
  }) async {
    final db = await _db.database;
    final now = DateTime.now().toIso8601String();
    final id = await db.insert('posts', {
      'title': title?.trim().isEmpty == true ? null : title?.trim(),
      'content': contentJson,
      'category_id': categoryId,
      'pinned': 0,
      'created_at': now,
      'updated_at': now,
    });
    for (final tid in tagIds.toSet()) {
      await db.insert('post_tags', {'post_id': id, 'tag_id': tid});
    }
    for (final p in newImagePaths) {
      await db.insert('images', {'post_id': id, 'image_path': p});
    }
    return id;
  }

  Future<void> updatePost({
    required int id,
    String? title,
    required String contentJson,
    int? categoryId,
    List<int> tagIds = const [],
    List<String> newImagePaths = const [],
    List<int> removedImageIds = const [],
  }) async {
    final db = await _db.database;
    final now = DateTime.now().toIso8601String();
    await db.update(
      'posts',
      {
        'title': title?.trim().isEmpty == true ? null : title?.trim(),
        'content': contentJson,
        'category_id': categoryId,
        'updated_at': now,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
    await db.delete('post_tags', where: 'post_id = ?', whereArgs: [id]);
    for (final tid in tagIds.toSet()) {
      await db.insert('post_tags', {'post_id': id, 'tag_id': tid});
    }
    for (final imgId in removedImageIds) {
      final rows = await db.query(
        'images',
        where: 'id = ? AND post_id = ?',
        whereArgs: [imgId, id],
      );
      if (rows.isNotEmpty) {
        final path = rows.first['image_path']! as String;
        await ImageStorage.deleteFileIfExists(path);
        await db.delete('images', where: 'id = ?', whereArgs: [imgId]);
      }
    }
    for (final p in newImagePaths) {
      await db.insert('images', {'post_id': id, 'image_path': p});
    }
  }

  Future<void> deletePost(int id) async {
    final images = await getImagesForPost(id);
    for (final img in images) {
      await ImageStorage.deleteFileIfExists(img.imagePath);
    }
    final db = await _db.database;
    await db.delete('posts', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> deletePosts(Iterable<int> ids) async {
    for (final id in ids) {
      await deletePost(id);
    }
  }

  Future<void> setPinned({required int postId, required bool pinned}) async {
    final db = await _db.database;
    await db.update(
      'posts',
      {'pinned': pinned ? 1 : 0},
      where: 'id = ?',
      whereArgs: [postId],
    );
  }
}
