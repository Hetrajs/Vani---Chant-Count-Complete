# Technical Requirements Document (TRD)
## Vani — Voice-Aware Mantra & Shlok Counter App

**Version:** 1.1  
**Date:** June 2026  
**Status:** Draft  
**Changelog:** v1.1 — Framework changed from React Native to Flutter (see §1.1 rationale)

---

## 1. Technology Stack

### 1.1 Mobile Framework

**Flutter (Dart, stable channel)**

Rationale:
- Flutter's Impeller rendering engine achieves 58–60 FPS on complex animated UIs — the count ring and waveform animations are exactly this kind of UI
- `vosk_flutter_service` is an actively maintained, first-party Flutter Vosk package (updated January 2026) with native binaries bundled — more mature than the React Native equivalent
- Single codebase for Android (v1) and iOS (v2), with better pixel-perfect control for the custom session screen
- Battery drain per 30-min session is acceptable (12% higher than React Native, but well within the < 8% target with careful optimization)
- No Expo dependency or bare-workflow ejection needed for native modules

### 1.2 Speech Recognition Engine

**Primary: Vosk (on-device, offline)**

| Property | Detail |
|----------|--------|
| Library | `vosk_flutter_service` (pub.dev, updated Jan 2026) |
| Models | `vosk-model-small-hi-0.22` (Hindi/Sanskrit) |
| Model size | ~50 MB (downloaded on first launch via built-in model loader) |
| Processing | Fully on-device, no internet required |
| Accuracy | ~85–90% for clear speech in Hindi |

**Fallback: Android SpeechRecognizer API**

Used if Vosk fails to initialize. Requires internet but has better OS-level noise handling. Clearly marked to user in settings.

### 1.3 Fuzzy Matching Engine

**Algorithm: Jaro-Winkler similarity + phoneme normalization**

```
matchScore = jaroWinkler(normalize(spokenText), normalize(targetMantra))
MATCH if matchScore ≥ 0.80 (configurable threshold)
```

Normalization steps:
1. Lowercase
2. Remove punctuation and diacritics
3. Devanagari → Roman transliteration (using `transliterate` Dart package or `aksharamukha` API)
4. Trim whitespace

Library: `string_similarity` (Dart/pub.dev) or custom Jaro-Winkler implementation in Dart.

### 1.4 Local Storage

**`sqflite` + `shared_preferences`**

| Data | Storage |
|------|---------|
| Mantra library | SQLite via `sqflite` (`mantras` table) |
| Session history | SQLite via `sqflite` (`sessions` table) |
| User preferences | `shared_preferences` |

No cloud database in v1. All data stays on device.

### 1.5 Audio (Completion Sounds)

**`just_audio` (Audio playback)**

- Completion sounds bundled as `.mp3` files in `/assets/audio/`
- Files: `bell.mp3`, `conch.mp3`, `om.mp3`
- Played via `AudioPlayer().setAsset()` + `.play()`

### 1.6 Haptics

**`flutter_vibrate` or `haptic_feedback` (built-in Flutter)**

- `HapticFeedback.lightImpact()` on each count increment
- `HapticFeedback.heavyImpact()` on completion

### 1.7 Notifications (Background Completion)

**`flutter_local_notifications`**

- Local notification pushed if session completes while app is backgrounded
- No push notification server required

---

## 2. System Architecture

```
┌─────────────────────────────────────────────────┐
│                   Flutter App                   │
│                                                 │
│  ┌──────────┐   ┌──────────────┐   ┌─────────┐ │
│  │  UI Layer │   │  Business    │   │ Storage │ │
│  │(Screens/ │   │  Logic Layer │   │ Layer   │ │
│  │ Widgets) │   │              │   │         │ │
│  └────┬─────┘   └──────┬───────┘   └────┬────┘ │
│       │                │                │      │
│  ┌────▼────────────────▼────────────────▼────┐ │
│  │              Service Layer                │ │
│  │  VoiceService | MatchService | AudioSvc   │ │
│  └────┬──────────────────────────────────────┘ │
│       │                                        │
│  ┌────▼──────────────────────────────────────┐ │
│  │        Native Plugins / Platform APIs     │ │
│  │  vosk_flutter_service | just_audio        │ │
│  │  HapticFeedback | sqflite                 │ │
│  └───────────────────────────────────────────┘ │
└─────────────────────────────────────────────────┘
```

---

## 3. Voice Detection Pipeline

```
Microphone Input
      │
      ▼
┌─────────────┐
│  Vosk STT   │  → Streaming partial results
│  Engine     │
└─────┬───────┘
      │ Raw transcript (string)
      ▼
┌─────────────────┐
│  Normalizer     │  → Lowercase, strip diacritics,
│                 │    transliterate Devanagari→Latin
└─────┬───────────┘
      │ Normalized string
      ▼
┌─────────────────────┐
│  Fuzzy Matcher      │  → Jaro-Winkler vs. stored mantra
│  (Jaro-Winkler)     │    text (also normalized)
└─────┬───────────────┘
      │ matchScore (0.0 – 1.0)
      ▼
┌────────────────────────────┐
│  Threshold Gate            │  matchScore ≥ 0.80?
│  + Cooldown (1.5s)         │  AND cooldown elapsed?
└─────┬──────────────────────┘
      │ YES → count += 1
      ▼
┌─────────────┐
│  Counter    │  Check if count == target
│  State      │  YES → trigger completion
└─────────────┘
```

**Cooldown logic:** After a successful match, a 1.5-second debounce window prevents double-counting a single long utterance.

---

## 4. Data Models

### 4.1 Mantra

```dart
class Mantra {
  final String id;           // UUID v4
  final String name;         // Display name e.g. "Gayatri Mantra"
  final String text;         // Full mantra text (Devanagari or Roman)
  final int targetCount;     // e.g. 108
  final DateTime createdAt;
  final DateTime updatedAt;
}
```

### 4.2 Session

```dart
class Session {
  final String id;           // UUID v4
  final String mantraId;     // FK → Mantra.id
  final DateTime startedAt;
  final DateTime? endedAt;
  final int targetCount;
  final int achievedCount;
  final bool isCompleted;    // true if achievedCount == targetCount
  final int durationSeconds;
}
```

### 4.3 UserPreferences

```dart
class UserPreferences {
  final String completionSound;   // 'bell' | 'conch' | 'om' | 'silent'
  final bool hapticsEnabled;
  final String uiLanguage;        // 'en' | 'hi'
  final String micSensitivity;    // 'low' | 'medium' | 'high'
  final bool screenWakeLock;
  final double matchThreshold;    // default 0.80
}
```

---

## 5. SQLite Schema

```sql
CREATE TABLE mantras (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  text TEXT NOT NULL,
  target_count INTEGER NOT NULL,
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL
);

CREATE TABLE sessions (
  id TEXT PRIMARY KEY,
  mantra_id TEXT NOT NULL REFERENCES mantras(id) ON DELETE CASCADE,
  started_at TEXT NOT NULL,
  ended_at TEXT,
  target_count INTEGER NOT NULL,
  achieved_count INTEGER NOT NULL DEFAULT 0,
  is_completed INTEGER NOT NULL DEFAULT 0,   -- SQLite boolean (0/1)
  duration_seconds INTEGER NOT NULL DEFAULT 0
);

CREATE INDEX idx_sessions_mantra_id ON sessions(mantra_id);
CREATE INDEX idx_sessions_started_at ON sessions(started_at);
```

---

## 6. State Management

**Riverpod** (Flutter-idiomatic, compile-safe, no boilerplate)

Providers:
- `mantraRepositoryProvider` — CRUD for mantra library
- `activeSessionProvider` — active session state (current count, timer, status)
- `preferencesProvider` — user settings (backed by `shared_preferences`)

---

## 7. Permission Handling

| Permission | Platform | When Requested |
|-----------|---------|----------------|
| `RECORD_AUDIO` | Android | On first session start |
| `FOREGROUND_SERVICE` | Android | To keep session alive when screen off |
| `POST_NOTIFICATIONS` | Android 13+ | At first launch (for completion alerts) |

All permissions use a pre-prompt screen explaining *why* the permission is needed before the OS dialog appears.

---

## 8. Performance Requirements

| Requirement | Target |
|-------------|--------|
| App cold start | < 2 seconds |
| Voice detection latency | < 1.5s after utterance ends |
| SQLite read (library load) | < 200ms for ≤ 500 mantras |
| Memory usage (active session) | < 150 MB |
| Battery drain per 30-min session | < 8% |

---

## 9. Error Handling

| Scenario | Behavior |
|----------|----------|
| Microphone permission denied | Show explanation screen with "Open Settings" button |
| Vosk model not loaded | Fallback to Android SpeechRecognizer; toast notification |
| Session interrupted (phone call) | Auto-pause; resume prompt on return |
| SQLite write failure | In-memory fallback + error toast; retry on next launch |
| Low battery (< 10%) | Show warning; offer to continue or end session |

---

## 10. Security & Privacy

- No audio data leaves the device
- No analytics SDK with audio access
- SQLite database is stored in app-private storage (not accessible to other apps)
- No user accounts or authentication in v1

---

## 11. Build & Deployment

| Item | Detail |
|------|--------|
| Build tool | Flutter CLI + `flutter build apk` / `flutter build appbundle` |
| Target SDK | Android 34 (min SDK 26 / Android 8.0) |
| Distribution | Google Play Store |
| CI/CD | GitHub Actions → `flutter build appbundle` on `main` merge |
| OTA updates | Not available in Flutter (full APK update required); use in-app update prompt via `in_app_update` package |
