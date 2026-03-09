import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class MyDatabaseHelper {
  static final MyDatabaseHelper _instance = MyDatabaseHelper._internal();
  static Database? _database;

  factory MyDatabaseHelper() => _instance;

  MyDatabaseHelper._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  // Khởi tạo Database
  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'music_app.db');

    return await openDatabase(
      path,
      version: 2,
      onCreate: (db, version) async {
        await db.execute(
          'CREATE TABLE songs(id INTEGER PRIMARY KEY AUTOINCREMENT, title TEXT, artist TEXT, url TEXT)',
        );
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute('ALTER TABLE songs ADD COLUMN url TEXT');
        }
      },
    );
  }

  // ================= CREATE =================
  Future<int> insertSong(String title, String artist, String url) async {
    final db = await database;
    return await db.insert('songs', {
      'title': title,
      'artist': artist,
      'url': url,
    });
  }

  // ================= READ =================
  Future<List<Map<String, dynamic>>> getSongs() async {
    final db = await database;
    return await db.query('songs');
  }

  // ================= UPDATE =================
  Future<int> updateSong(
    int id,
    String title,
    String artist,
    String url,
  ) async {
    final db = await database;
    return await db.update(
      'songs',
      {'title': title, 'artist': artist, 'url': url},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ================= DELETE =================
  Future<int> deleteSong(int id) async {
    final db = await database;
    return await db.delete('songs', where: 'id = ?', whereArgs: [id]);
  }
}
