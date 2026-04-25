import '../database/database_helper.dart';
import '../models/category.dart';

class CategoryRepository {
  CategoryRepository(this._db);

  final DatabaseHelper _db;

  Future<List<Category>> getAll() async {
    final db = await _db.database;
    final rows = await db.query('categories', orderBy: 'name ASC');
    return rows.map(Category.fromMap).toList();
  }

  Future<Category?> getById(int id) async {
    final db = await _db.database;
    final rows = await db.query('categories', where: 'id = ?', whereArgs: [id]);
    if (rows.isEmpty) return null;
    return Category.fromMap(rows.first);
  }

  Future<int> insert(String name) async {
    final db = await _db.database;
    return db.insert('categories', {'name': name.trim()});
  }

  Future<void> update(int id, String name) async {
    final db = await _db.database;
    await db.update(
      'categories',
      {'name': name.trim()},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> delete(int id) async {
    final db = await _db.database;
    await db.delete('categories', where: 'id = ?', whereArgs: [id]);
  }
}
