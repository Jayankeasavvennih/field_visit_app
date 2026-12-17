import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();
  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    final path = p.join(await getDatabasesPath(), 'field_visits.db');
    _database = await openDatabase(path, version: 1, onCreate: (db, version) {
      return db.execute('''CREATE TABLE visits (
        id TEXT PRIMARY KEY,
        shopName TEXT NOT NULL,
        outcome TEXT NOT NULL,
        note TEXT NOT NULL,
        createdAt TEXT NOT NULL,
        syncStatus TEXT NOT NULL,
        lastSyncAttempt TEXT,
        retryCount INTEGER NOT NULL DEFAULT 0
      )''');
    });
    return _database!;
  }
}
