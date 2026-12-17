import 'package:sqflite/sqflite.dart';

import '../database/database_helper.dart';
import '../models/visit.dart';
import 'visit_repository.dart';

class SqliteVisitRepository implements VisitRepository {
  SqliteVisitRepository(this._helper);
  final DatabaseHelper _helper;

  @override
  Future<void> insert(Visit visit) async {
    final db = await _helper.database;
    await db.insert('visits', visit.toMap(), conflictAlgorithm: ConflictAlgorithm.abort);
  }

  @override
  Future<List<Visit>> getToday() async {
    final db = await _helper.database;
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day);
    final end = start.add(const Duration(days: 1));
    final rows = await db.query('visits',
        where: 'createdAt >= ? AND createdAt < ?',
        whereArgs: [start.toIso8601String(), end.toIso8601String()],
        orderBy: 'createdAt DESC');
    return rows.map(Visit.fromMap).toList();
  }

  @override
  Future<List<Visit>> getNeedingSync() async {
    final db = await _helper.database;
    final rows = await db.query('visits',
        where: 'syncStatus != ?', whereArgs: [SyncStatus.synced.name]);
    return rows.map(Visit.fromMap).toList();
  }

  @override
  Future<void> update(Visit visit) async {
    final db = await _helper.database;
    await db.update('visits', visit.toMap(), where: 'id = ?', whereArgs: [visit.id]);
  }
}
