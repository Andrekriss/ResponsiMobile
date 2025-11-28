import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/restoran_model.dart';

class DatabaseHelper {
  static Database? _database;

  Future<Database> get database async {
    _database ??= await _initDb();
    return _database!;
  }

  Future<Database> _initDb() async {
    String path = join(await getDatabasesPath(), 'resto_app.db');
    return await openDatabase(path, version: 1, onCreate: (db, version) async {
      await db.execute('''
        CREATE TABLE favorites(
          id TEXT PRIMARY KEY, name TEXT, description TEXT, 
          pictureId TEXT, city TEXT, rating REAL
        )
      ''');
    });
  }

  Future<void> insertFav(Restaurant r) async {
    final db = await database;
    await db.insert('favorites', r.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> removeFav(String id) async {
    final db = await database;
    await db.delete('favorites', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Restaurant>> getFavs() async {
    final db = await database;
    final maps = await db.query('favorites');
    return List.generate(maps.length, (i) => Restaurant.fromMap(maps[i]));
  }

  Future<bool> isFav(String id) async {
    final db = await database;
    final maps = await db.query('favorites', where: 'id = ?', whereArgs: [id]);
    return maps.isNotEmpty;
  }
}