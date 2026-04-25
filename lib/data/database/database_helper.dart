import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import '../models/post.dart' show sampleWelcomeContentJson;

class DatabaseHelper {
  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    final dir = await getApplicationDocumentsDirectory();
    final path = p.join(dir.path, 'quillio.db');
    _db = await openDatabase(
      path,
      version: 2,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute(
            'ALTER TABLE posts ADD COLUMN pinned INTEGER NOT NULL DEFAULT 0;',
          );
        }
      },
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE categories (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL UNIQUE
          );
        ''');
        await db.execute('''
          CREATE TABLE tags (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL UNIQUE
          );
        ''');
        await db.execute('''
          CREATE TABLE posts (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT,
            content TEXT NOT NULL,
            category_id INTEGER,
            pinned INTEGER NOT NULL DEFAULT 0,
            created_at TEXT NOT NULL,
            updated_at TEXT NOT NULL,
            FOREIGN KEY (category_id) REFERENCES categories (id) ON DELETE SET NULL
          );
        ''');
        await db.execute('''
          CREATE TABLE post_tags (
            post_id INTEGER NOT NULL,
            tag_id INTEGER NOT NULL,
            PRIMARY KEY (post_id, tag_id),
            FOREIGN KEY (post_id) REFERENCES posts (id) ON DELETE CASCADE,
            FOREIGN KEY (tag_id) REFERENCES tags (id) ON DELETE CASCADE
          );
        ''');
        await db.execute('''
          CREATE TABLE images (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            post_id INTEGER NOT NULL,
            image_path TEXT NOT NULL,
            FOREIGN KEY (post_id) REFERENCES posts (id) ON DELETE CASCADE
          );
        ''');

        final now = DateTime.now().toIso8601String();
        for (final name in [
          'General',
          'Notes',
          'Tutorials',
        ]) {
          await db.insert('categories', {'name': name});
        }
        for (final name in [
          'personal',
          'work',
          'draft',
        ]) {
          await db.insert('tags', {'name': name});
        }
        // Sample post
        final sampleContent = sampleWelcomeContentJson();
        await db.insert('posts', {
          'title': 'Welcome to Quillio',
          'content': sampleContent,
          'category_id': 1,
          'pinned': 1,
          'created_at': now,
          'updated_at': now,
        });
        await db.insert('post_tags', {'post_id': 1, 'tag_id': 1});
        await db.insert('post_tags', {'post_id': 1, 'tag_id': 3});
      },
    );
    return _db!;
  }

  Future<void> close() async {
    await _db?.close();
    _db = null;
  }
}
