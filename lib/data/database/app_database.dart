import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../../core/constants/app_constants.dart';

/// Manages SQLite database initialisation and migrations
class AppDatabase {
  AppDatabase._();

  static final AppDatabase instance = AppDatabase._();

  Database? _db;

  Future<Database> get database async {
    _db ??= await _initDatabase();
    return _db!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, AppConstants.dbName);

    return await openDatabase(
      path,
      version: AppConstants.dbVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await _applyMigration001(db);
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 1) {
      await _applyMigration001(db);
    }
    // Future migrations: if (oldVersion < 2) { await _applyMigration002(db); }
  }

  Future<void> _applyMigration001(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS mantras (
        id           TEXT    PRIMARY KEY,
        name         TEXT    NOT NULL,
        text         TEXT    NOT NULL,
        target_count INTEGER NOT NULL CHECK (target_count > 0),
        sort_order   INTEGER NOT NULL DEFAULT 0,
        created_at   TEXT    NOT NULL,
        updated_at   TEXT    NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS sessions (
        id               TEXT    PRIMARY KEY,
        mantra_id        TEXT    NOT NULL REFERENCES mantras(id) ON DELETE CASCADE,
        started_at       TEXT    NOT NULL,
        ended_at         TEXT,
        target_count     INTEGER NOT NULL,
        achieved_count   INTEGER NOT NULL DEFAULT 0 CHECK (achieved_count >= 0),
        is_completed     INTEGER NOT NULL DEFAULT 0 CHECK (is_completed IN (0, 1)),
        duration_seconds INTEGER NOT NULL DEFAULT 0 CHECK (duration_seconds >= 0),
        notes            TEXT
      )
    ''');

    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_sessions_mantra_id
        ON sessions (mantra_id)
    ''');

    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_sessions_started_at
        ON sessions (started_at DESC)
    ''');
  }

  Future<void> close() async {
    await _db?.close();
    _db = null;
  }
}
