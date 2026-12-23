import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../../models/prediction.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._();
  DatabaseHelper._();
  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _init();
    return _db!;
  }

  Future<Database> _init() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'rased.db');
    return openDatabase(path, version: 1, onCreate: (db, v) async {
      await db.execute('''
        CREATE TABLE predictions (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          predicted_class TEXT NOT NULL,
          confidence REAL NOT NULL,
          all_probabilities TEXT,
          model_used TEXT NOT NULL,
          image_path TEXT,
          created_at TEXT NOT NULL
        )
      ''');
    });
  }

  Future<int> insert(Prediction p) async {
    final db = await database;
    return db.insert('predictions', p.toMap()..remove('id'));
  }

  Future<List<Prediction>> getAll() async {
    final db = await database;
    final rows = await db.query('predictions', orderBy: 'created_at DESC');
    return rows.map(Prediction.fromMap).toList();
  }

  Future<int> delete(int id) async {
    final db = await database;
    return db.delete('predictions', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> clear() async {
    final db = await database;
    return db.delete('predictions');
  }
}
