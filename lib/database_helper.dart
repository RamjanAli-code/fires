import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
class DatabaseHelper {
  static Database? _database;
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await initDB();
    return _database!;
  }
  initDB() async {
    String path = join(await getDatabasesPath(), 'user.db');
    return await openDatabase(
      path,
      version: 2,
      onCreate: (db, version) async {
        await db.execute(
            '''
          CREATE TABLE users(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            email TEXT,
            password TEXT,
            role TEXT
          )
          '''
        );
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        await db.execute("ALTER TABLE users ADD COLUMN role TEXT");
      },
    );
  }
  Future<int> signup(String email, String password, String role) async {
    final db = await database;
    return await db.insert('users', {
      'email': email,
      'password': password,
      'role': role,
    });
  }
  Future<Map<String, String>?> login(
      String email, String password) async {

    final db = await database;
    var result = await db.query(
      'users',
      where: "email=? AND password=?",
      whereArgs: [email, password],
    );
    if (result.isNotEmpty) {
      return {
        "email": result.first["email"].toString(),
        "role": result.first["role"].toString(),
      };
    }
    return null;
  }
}