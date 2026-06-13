# Backend Schema Document
## Vani — Voice-Aware Mantra & Shlok Counter App

**Version:** 1.0  
**Date:** June 2026  
**Note:** Vani v1 is a fully offline, client-only app. There is no remote backend. This document covers the **on-device SQLite schema**, state management data structures, and the v2 cloud sync extension design.

---

## 1. On-Device Storage Architecture

```
┌─────────────────────────────────────────────┐
│              React Native App               │
│                                             │
│  ┌──────────────────┐  ┌─────────────────┐  │
│  │   Zustand Store  │  │   AsyncStorage  │  │
│  │  (runtime state) │  │  (preferences)  │  │
│  └──────────────────┘  └─────────────────┘  │
│                                             │
│  ┌──────────────────────────────────────┐   │
│  │         expo-sqlite (SQLite)         │   │
│  │  mantras table | sessions table      │   │
│  └──────────────────────────────────────┘   │
└─────────────────────────────────────────────┘
```

---

## 2. SQLite Database

### 2.1 Database Name

`vani.db` — stored at app-private path:  
`/data/data/com.vani.app/databases/vani.db`

### 2.2 Table: `mantras`

Stores all user-created mantra and shloka entries.

```sql
CREATE TABLE IF NOT EXISTS mantras (
  id           TEXT    PRIMARY KEY,        -- UUID v4
  name         TEXT    NOT NULL,           -- Display name e.g. "Gayatri Mantra"
  text         TEXT    NOT NULL,           -- Full mantra text (Devanagari or Roman)
  target_count INTEGER NOT NULL            -- Number of repetitions (e.g. 108)
                       CHECK (target_count > 0),
  sort_order   INTEGER NOT NULL DEFAULT 0, -- User-defined display order
  created_at   TEXT    NOT NULL,           -- ISO 8601 datetime
  updated_at   TEXT    NOT NULL            -- ISO 8601 datetime
);
```

**Column Details:**

| Column | Type | Constraints | Notes |
|--------|------|-------------|-------|
| `id` | TEXT | PRIMARY KEY | UUID v4 generated client-side |
| `name` | TEXT | NOT NULL | Max 100 chars enforced in UI |
| `text` | TEXT | NOT NULL | No size limit; supports Devanagari Unicode |
| `target_count` | INTEGER | > 0 | Preset or custom value |
| `sort_order` | INTEGER | DEFAULT 0 | Lower = appears higher in list |
| `created_at` | TEXT | NOT NULL | `YYYY-MM-DDTHH:mm:ss.sssZ` |
| `updated_at` | TEXT | NOT NULL | Updated on every edit |

**Sample Data:**

```sql
INSERT INTO mantras VALUES (
  'a1b2c3d4-e5f6-7890-abcd-ef1234567890',
  'Gayatri Mantra',
  'ॐ भूर्भुव: स्व: तत्सवितुर्वरेण्यं भर्गो देवस्य धीमहि धियो यो न: प्रचोदयात्',
  108,
  0,
  '2026-06-12T06:00:00.000Z',
  '2026-06-12T06:00:00.000Z'
);
```

---

### 2.3 Table: `sessions`

Logs every session started (complete or partial).

```sql
CREATE TABLE IF NOT EXISTS sessions (
  id               TEXT     PRIMARY KEY,       -- UUID v4
  mantra_id        TEXT     NOT NULL
                            REFERENCES mantras(id) ON DELETE CASCADE,
  started_at       TEXT     NOT NULL,           -- ISO 8601 datetime
  ended_at         TEXT,                        -- NULL if interrupted/ongoing
  target_count     INTEGER  NOT NULL,           -- Snapshot of target at session start
  achieved_count   INTEGER  NOT NULL DEFAULT 0
                            CHECK (achieved_count >= 0),
  is_completed     INTEGER  NOT NULL DEFAULT 0  -- 0 = partial, 1 = completed
                            CHECK (is_completed IN (0, 1)),
  duration_seconds INTEGER  NOT NULL DEFAULT 0
                            CHECK (duration_seconds >= 0),
  notes            TEXT                         -- Reserved for future use
);

CREATE INDEX IF NOT EXISTS idx_sessions_mantra_id
  ON sessions (mantra_id);

CREATE INDEX IF NOT EXISTS idx_sessions_started_at
  ON sessions (started_at DESC);
```

**Column Details:**

| Column | Type | Constraints | Notes |
|--------|------|-------------|-------|
| `id` | TEXT | PRIMARY KEY | UUID v4 |
| `mantra_id` | TEXT | FK → mantras | Cascade delete when mantra deleted |
| `started_at` | TEXT | NOT NULL | Session start timestamp |
| `ended_at` | TEXT | nullable | NULL if session was force-killed |
| `target_count` | INTEGER | NOT NULL | Snapshot (mantra target may change later) |
| `achieved_count` | INTEGER | ≥ 0 | Incremented in real-time during session |
| `is_completed` | INTEGER | 0 or 1 | 1 when `achieved_count == target_count` |
| `duration_seconds` | INTEGER | ≥ 0 | Calculated from start to end |
| `notes` | TEXT | nullable | Reserved; not exposed in v1 UI |

---

### 2.4 Migrations

Versioned migrations handled via `expo-sqlite` pragma:

```sql
-- Check current version
PRAGMA user_version;

-- Set after applying migration
PRAGMA user_version = 1;
```

**Migration 001 — Initial Schema (v1.0)**

```sql
-- Migration 001: initial schema
PRAGMA user_version = 1;

CREATE TABLE IF NOT EXISTS mantras ( ... );
CREATE TABLE IF NOT EXISTS sessions ( ... );
CREATE INDEX IF NOT EXISTS idx_sessions_mantra_id ON sessions (mantra_id);
CREATE INDEX IF NOT EXISTS idx_sessions_started_at ON sessions (started_at DESC);
```

Migration runner at app startup:

```typescript
async function runMigrations(db: SQLiteDatabase): Promise<void> {
  const version = await db.getFirstAsync<{ user_version: number }>(
    'PRAGMA user_version'
  );
  const currentVersion = version?.user_version ?? 0;

  if (currentVersion < 1) {
    await applyMigration001(db);
  }
  // Future: if (currentVersion < 2) { await applyMigration002(db); }
}
```

---

## 3. Zustand State Stores

### 3.1 `mantraStore`

Runtime store — mirrors SQLite, with CRUD operations.

```typescript
interface MantraStore {
  mantras: Mantra[];

  // Actions
  loadMantras: () => Promise<void>;
  addMantra: (input: CreateMantraInput) => Promise<Mantra>;
  updateMantra: (id: string, updates: Partial<Mantra>) => Promise<void>;
  deleteMantra: (id: string) => Promise<void>;
  reorderMantras: (orderedIds: string[]) => Promise<void>;
}
```

### 3.2 `sessionStore`

Tracks the currently active session in real-time.

```typescript
interface SessionStore {
  // Active session state
  activeSession: ActiveSession | null;

  // Actions
  startSession: (mantra: Mantra) => Promise<void>;
  incrementCount: () => void;              // Called by VoiceService on match
  pauseSession: () => void;
  resumeSession: () => void;
  endSession: () => Promise<Session>;      // Persists to SQLite, returns final record
  completeSession: () => Promise<Session>; // Called when achieved == target
}

interface ActiveSession {
  sessionId: string;
  mantra: Mantra;
  targetCount: number;
  achievedCount: number;
  status: 'active' | 'paused';
  startedAt: Date;
  pausedAt: Date | null;
  elapsedSeconds: number;    // Total non-paused time
}
```

### 3.3 `preferencesStore`

Persisted to AsyncStorage; loaded on app start.

```typescript
interface PreferencesStore {
  preferences: UserPreferences;
  updatePreference: <K extends keyof UserPreferences>(
    key: K,
    value: UserPreferences[K]
  ) => Promise<void>;
}

interface UserPreferences {
  completionSound: 'bell' | 'conch' | 'om' | 'silent';
  hapticsEnabled: boolean;
  uiLanguage: 'en' | 'hi';
  micSensitivity: 'low' | 'medium' | 'high';
  screenWakeLock: boolean;
  matchThreshold: number;       // 0.70 – 0.95, default 0.80
}
```

**AsyncStorage Key:** `@vani/preferences`

---

## 4. Key Queries

### 4.1 Load Mantra Library

```sql
SELECT * FROM mantras
ORDER BY sort_order ASC, created_at ASC;
```

### 4.2 Get Last Session for a Mantra (for "Last completed" display)

```sql
SELECT * FROM sessions
WHERE mantra_id = ?
  AND is_completed = 1
ORDER BY started_at DESC
LIMIT 1;
```

### 4.3 Save Session on Completion

```sql
INSERT INTO sessions (
  id, mantra_id, started_at, ended_at,
  target_count, achieved_count, is_completed, duration_seconds
) VALUES (?, ?, ?, ?, ?, ?, 1, ?);
```

### 4.4 Save Partial Session (interrupted)

```sql
INSERT INTO sessions (
  id, mantra_id, started_at, ended_at,
  target_count, achieved_count, is_completed, duration_seconds
) VALUES (?, ?, ?, ?, ?, ?, 0, ?);
```

### 4.5 History Screen (all sessions, newest first)

```sql
SELECT
  s.id,
  s.started_at,
  s.target_count,
  s.achieved_count,
  s.is_completed,
  s.duration_seconds,
  m.name AS mantra_name
FROM sessions s
JOIN mantras m ON s.mantra_id = m.id
ORDER BY s.started_at DESC
LIMIT 100;
```

### 4.6 Delete Mantra (cascades to sessions)

```sql
DELETE FROM mantras WHERE id = ?;
-- sessions are auto-deleted via ON DELETE CASCADE
```

---

## 5. AsyncStorage Keys Reference

| Key | Type | Description |
|-----|------|-------------|
| `@vani/preferences` | JSON | UserPreferences object |
| `@vani/onboarding_complete` | `"true"` | Set after first onboarding |
| `@vani/vosk_model_downloaded` | `"true"` | Set after Vosk model download |

---

## 6. File System (Assets & Media)

```
assets/
  audio/
    bell.mp3          ← Completion sound option 1
    conch.mp3         ← Completion sound option 2
    om.mp3            ← Completion sound option 3
  vosk/
    vosk-model-small-hi-0.22/  ← Bundled or downloaded to app cache
      am/
      conf/
      graph/
      ivector/
```

Vosk model path at runtime:
```
/data/data/com.vani.app/cache/vosk-model-small-hi-0.22/
```

---

## 7. v2 Cloud Sync Schema (Future — Design Only)

When cloud sync is added in v2, the schema expands to support multi-device:

```sql
-- v2 addition: soft delete + sync metadata
ALTER TABLE mantras ADD COLUMN deleted_at TEXT;          -- soft delete
ALTER TABLE mantras ADD COLUMN server_id TEXT UNIQUE;    -- remote UUID
ALTER TABLE mantras ADD COLUMN synced_at TEXT;           -- last successful sync

ALTER TABLE sessions ADD COLUMN server_id TEXT UNIQUE;
ALTER TABLE sessions ADD COLUMN synced_at TEXT;
```

**v2 REST API (planned endpoints):**

| Method | Path | Description |
|--------|------|-------------|
| `GET` | `/api/v1/mantras` | Fetch all mantras for account |
| `POST` | `/api/v1/mantras` | Create mantra |
| `PATCH` | `/api/v1/mantras/:id` | Update mantra |
| `DELETE` | `/api/v1/mantras/:id` | Soft delete mantra |
| `POST` | `/api/v1/sessions/batch` | Sync session history |
| `POST` | `/api/v1/auth/google` | OAuth login (Google) |

v2 backend stack: **FastAPI + PostgreSQL + pgvector + AWS S3 (audio assets)**
