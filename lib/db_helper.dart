import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DBHelper {
  static Future<Database> initDB() async {
    final path = await getDatabasesPath();
    return openDatabase(
      join(path, 'notes.db'),
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE notes(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT,
            description TEXT
          )
        ''');
      },
    );
  }

  static Future<int> insert(String title, String description) async {
    final db = await initDB();
    return await db.insert('notes', {'title': title, 'description': description});
  }

  static Future<List<Map<String, dynamic>>> getNotes() async {
    final db = await initDB();
    return await db.query('notes');
  }

  static Future<int> update(int id, String title, String description) async {
    final db = await initDB();
    return await db.update(
      'notes',
      {'title': title, 'description': description},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  static Future<int> delete(int id) async {
    final db = await initDB();
    return await db.delete('notes', where: 'id = ?', whereArgs: [id]);
  }
}
