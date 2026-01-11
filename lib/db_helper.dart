import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DBHelper {
  static Database? _db;

  static Future<Database> get db async {
    if (_db != null) return _db!;
    _db = await initDb();
    return _db!;
  }

  static Future<Database> initDb() async {
    String path = join(await getDatabasesPath(), 'kantin.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: (Database db, int version) async {
        await db.execute('''
          CREATE TABLE users (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            username TEXT,
            password TEXT
          )
        ''');

        // USER DEFAULT
        await db.insert('users', {
          'username': 'admin',
          'password': '1234',
        });
      },
    );
  }

  // login
  static Future<bool> login(String username, String password) async {
    try {
      final dbClient = await db;
      var result = await dbClient.query(
        'users',
        where: 'username = ? AND password = ?',
        whereArgs: [username, password],
      );
      print("Login query result: $result"); // debug
      return result.isNotEmpty;
    } catch (e) {
      print("Error login: $e");
      return false;
    }
  }

  // tambah user baru
  static Future<bool> addUser(String username, String password) async {
    try {
      final dbClient = await db;
      await dbClient.insert('users', {
        'username': username,
        'password': password,
      });
      return true;
    } catch (e) {
      print("Error addUser: $e");
      return false;
    }
  }
}
