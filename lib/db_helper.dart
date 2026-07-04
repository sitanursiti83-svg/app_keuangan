import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DbHelper {
  static Database? _database;
  static const String _tableName = 'users';

  Future<Database> get db async {
    _database ??= await initDb();
    return _database!;
  }

  Future<Database> initDb() async {
    final path = join(await getDatabasesPath(), 'user_data.db');

    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE IF NOT EXISTS $_tableName (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            username TEXT NOT NULL UNIQUE,
            password TEXT NOT NULL
          )
        ''');
      },
      onOpen: (db) async {
        await db.execute('''
          CREATE TABLE IF NOT EXISTS $_tableName (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            username TEXT NOT NULL UNIQUE,
            password TEXT NOT NULL
          )
        ''');
      },
    );
  }

  Future<int> register(String username, String password) async {
    final dbClient = await db;
    final cleanedUsername = username.trim();

    if (cleanedUsername.isEmpty || password.isEmpty) {
      throw Exception('Username dan password tidak boleh kosong');
    }

    return dbClient.insert(_tableName, {
      'username': cleanedUsername,
      'password': password,
    });
  }

  Future<bool> checkLogin(String username, String password) async {
    final dbClient = await db;
    final result = await dbClient.query(
      _tableName,
      where: 'username = ? AND password = ?',
      whereArgs: [username.trim(), password],
    );

    return result.isNotEmpty;
  }
}