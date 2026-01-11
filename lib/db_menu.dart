import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DBMenu {
  DBMenu._();
  static final DBMenu instance = DBMenu._();
  static Database? _db;

  Future<Database> get database async {
    _db ??= await _initDB();
    return _db!;
  }

  Future<Database> _initDB() async {
    final path = join(await getDatabasesPath(), 'menu.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: (db, _) async {
        await db.execute('''
        CREATE TABLE menu (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          nama TEXT,
          deskripsi TEXT,
          harga INTEGER,
          kategori TEXT,
          status TEXT,
          imagePath TEXT
        )
        ''');
      },
    );
  }

  Future<List<Map<String, dynamic>>> getMenus() async {
    final db = await database;
    return db.query('menu', orderBy: 'id DESC');
  }

  Future<void> insertMenu(Map<String, dynamic> data) async {
    final db = await database;
    await db.insert('menu', data);
  }

  Future<void> updateMenu(int id, Map<String, dynamic> data) async {
    final db = await database;
    await db.update('menu', data, where: 'id=?', whereArgs: [id]);
  }

  Future<void> deleteMenu(int id) async {
    final db = await database;
    await db.delete('menu', where: 'id=?', whereArgs: [id]);
  }

  //  Method baru: hapus semua menu
  Future<void> deleteAllMenus() async {
    final db = await database;
    await db.delete('menu');
  }
}
