import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';
import '../database/app_database.dart';
import '../models/mantra.dart';

/// CRUD operations for the mantras table
class MantraRepository {
  MantraRepository();

  final _uuid = const Uuid();

  Future<Database> get _db async => AppDatabase.instance.database;

  // ── Create ────────────────────────────────────────────────────────────────

  Future<Mantra> insert({
    required String name,
    required String text,
    required int targetCount,
  }) async {
    final db = await _db;
    final now = DateTime.now();

    // Determine next sort_order
    final result = await db.rawQuery(
      'SELECT COALESCE(MAX(sort_order), -1) + 1 AS next_order FROM mantras',
    );
    final nextOrder = result.first['next_order'] as int? ?? 0;

    final mantra = Mantra(
      id: _uuid.v4(),
      name: name.trim(),
      text: text.trim(),
      targetCount: targetCount,
      sortOrder: nextOrder,
      createdAt: now,
      updatedAt: now,
    );

    await db.insert('mantras', mantra.toMap());
    return mantra;
  }

  // ── Read ──────────────────────────────────────────────────────────────────

  Future<List<Mantra>> getAll() async {
    final db = await _db;
    final rows = await db.query(
      'mantras',
      orderBy: 'sort_order ASC, created_at ASC',
    );
    return rows.map(Mantra.fromMap).toList();
  }

  Future<Mantra?> getById(String id) async {
    final db = await _db;
    final rows = await db.query('mantras', where: 'id = ?', whereArgs: [id]);
    if (rows.isEmpty) return null;
    return Mantra.fromMap(rows.first);
  }

  Future<DateTime?> getLastCompletedAt(String mantraId) async {
    final db = await _db;
    final rows = await db.rawQuery('''
      SELECT started_at FROM sessions
      WHERE mantra_id = ? AND is_completed = 1
      ORDER BY started_at DESC
      LIMIT 1
    ''', [mantraId]);
    if (rows.isEmpty) return null;
    return DateTime.parse(rows.first['started_at'] as String);
  }

  // ── Update ────────────────────────────────────────────────────────────────

  Future<void> update(Mantra mantra) async {
    final db = await _db;
    final updated = mantra.copyWith(updatedAt: DateTime.now());
    await db.update(
      'mantras',
      updated.toMap(),
      where: 'id = ?',
      whereArgs: [mantra.id],
    );
  }

  Future<void> reorder(List<String> orderedIds) async {
    final db = await _db;
    final batch = db.batch();
    for (int i = 0; i < orderedIds.length; i++) {
      batch.update(
        'mantras',
        {'sort_order': i, 'updated_at': DateTime.now().toIso8601String()},
        where: 'id = ?',
        whereArgs: [orderedIds[i]],
      );
    }
    await batch.commit(noResult: true);
  }

  // ── Delete ────────────────────────────────────────────────────────────────

  Future<void> delete(String id) async {
    final db = await _db;
    await db.delete('mantras', where: 'id = ?', whereArgs: [id]);
    // Sessions cascade-deleted by FK constraint
  }
}
