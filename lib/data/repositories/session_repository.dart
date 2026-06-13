import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';
import '../database/app_database.dart';
import '../models/session.dart';

/// CRUD operations for the sessions table
class SessionRepository {
  SessionRepository();

  final _uuid = const Uuid();

  Future<Database> get _db async => AppDatabase.instance.database;

  // ── Create ────────────────────────────────────────────────────────────────

  Future<String> createSession({
    required String mantraId,
    required int targetCount,
  }) async {
    final db = await _db;
    final id = _uuid.v4();
    final now = DateTime.now();

    await db.insert('sessions', {
      'id': id,
      'mantra_id': mantraId,
      'started_at': now.toIso8601String(),
      'ended_at': null,
      'target_count': targetCount,
      'achieved_count': 0,
      'is_completed': 0,
      'duration_seconds': 0,
      'notes': null,
    });

    return id;
  }

  // ── Update ────────────────────────────────────────────────────────────────

  Future<void> finalizeSession({
    required String sessionId,
    required int achievedCount,
    required bool isCompleted,
    required int durationSeconds,
  }) async {
    final db = await _db;
    await db.update(
      'sessions',
      {
        'ended_at': DateTime.now().toIso8601String(),
        'achieved_count': achievedCount,
        'is_completed': isCompleted ? 1 : 0,
        'duration_seconds': durationSeconds,
      },
      where: 'id = ?',
      whereArgs: [sessionId],
    );
  }

  // ── Read ──────────────────────────────────────────────────────────────────

  Future<List<Session>> getHistory({int limit = 100}) async {
    final db = await _db;
    final rows = await db.rawQuery('''
      SELECT
        s.id,
        s.mantra_id,
        m.name AS mantra_name,
        s.started_at,
        s.ended_at,
        s.target_count,
        s.achieved_count,
        s.is_completed,
        s.duration_seconds,
        s.notes
      FROM sessions s
      JOIN mantras m ON s.mantra_id = m.id
      ORDER BY s.started_at DESC
      LIMIT $limit
    ''');
    return rows.map(Session.fromMap).toList();
  }

  Future<Session?> getLastCompletedForMantra(String mantraId) async {
    final db = await _db;
    final rows = await db.rawQuery('''
      SELECT
        s.id,
        s.mantra_id,
        m.name AS mantra_name,
        s.started_at,
        s.ended_at,
        s.target_count,
        s.achieved_count,
        s.is_completed,
        s.duration_seconds,
        s.notes
      FROM sessions s
      JOIN mantras m ON s.mantra_id = m.id
      WHERE s.mantra_id = ? AND s.is_completed = 1
      ORDER BY s.started_at DESC
      LIMIT 1
    ''', [mantraId]);
    if (rows.isEmpty) return null;
    return Session.fromMap(rows.first);
  }

  // ── Delete ────────────────────────────────────────────────────────────────

  Future<void> deleteSessionsForMantra(String mantraId) async {
    final db = await _db;
    await db.delete('sessions', where: 'mantra_id = ?', whereArgs: [mantraId]);
  }

  // ── Stats ─────────────────────────────────────────────────────────────────

  /// Returns aggregate statistics across all sessions.
  Future<SessionStats> getStats() async {
    final db = await _db;

    // Total / completed counts
    final countRows = await db.rawQuery('''
      SELECT
        COUNT(*) AS total,
        SUM(CASE WHEN is_completed = 1 THEN 1 ELSE 0 END) AS completed
      FROM sessions
      WHERE ended_at IS NOT NULL
    ''');

    final total = (countRows.first['total'] as int?) ?? 0;
    final completed = (countRows.first['completed'] as int?) ?? 0;

    // Current streak: count consecutive calendar days (ending today)
    // where at least one completed session exists, going backwards.
    final dateRows = await db.rawQuery('''
      SELECT DISTINCT DATE(started_at) AS day
      FROM sessions
      WHERE is_completed = 1
      ORDER BY day DESC
    ''');

    int streak = 0;
    if (dateRows.isNotEmpty) {
      DateTime cursor = DateTime.now();
      final today = _dateOnly(cursor);

      for (final row in dateRows) {
        final day = DateTime.parse(row['day'] as String);
        final diff = today.difference(day).inDays - streak;
        if (diff == 0) {
          streak++;
        } else {
          break;
        }
      }
    }

    return SessionStats(
      totalSessions: total,
      completedSessions: completed,
      currentStreak: streak,
    );
  }

  static DateTime _dateOnly(DateTime dt) =>
      DateTime(dt.year, dt.month, dt.day);
}

/// Aggregate stats returned by [SessionRepository.getStats].
class SessionStats {
  const SessionStats({
    required this.totalSessions,
    required this.completedSessions,
    required this.currentStreak,
  });

  final int totalSessions;
  final int completedSessions;
  final int currentStreak;
}
