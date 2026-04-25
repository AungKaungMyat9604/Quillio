import '../database/database_helper.dart';
import '../models/tag.dart';

class TagRepository {
  TagRepository(this._db);

  final DatabaseHelper _db;

  Future<List<Tag>> getAll() async {
    final db = await _db.database;
    final rows = await db.query('tags', orderBy: 'name ASC');
    return rows.map(Tag.fromMap).toList();
  }

  Future<Tag?> getById(int id) async {
    final db = await _db.database;
    final rows = await db.query('tags', where: 'id = ?', whereArgs: [id]);
    if (rows.isEmpty) return null;
    return Tag.fromMap(rows.first);
  }

  /// Returns id of existing or newly inserted tag.
  Future<int> getOrCreateByName(String raw) async {
    final name = raw.trim();
    if (name.isEmpty) throw ArgumentError('Tag name empty');
    final db = await _db.database;
    final existing = await db.query(
      'tags',
      where: 'LOWER(name) = LOWER(?)',
      whereArgs: [name],
      limit: 1,
    );
    if (existing.isNotEmpty) return existing.first['id']! as int;
    return db.insert('tags', {'name': name});
  }

  Future<void> update(int id, String name) async {
    final db = await _db.database;
    await db.update(
      'tags',
      {'name': name.trim()},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> delete(int id) async {
    final db = await _db.database;
    await db.delete('tags', where: 'id = ?', whereArgs: [id]);
  }
}
