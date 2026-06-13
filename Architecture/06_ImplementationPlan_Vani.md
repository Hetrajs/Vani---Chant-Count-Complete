# Implementation Plan
## Vani — Voice-Aware Mantra & Shlok Counter App

**Version:** 1.0  
**Date:** June 2026  
**Format:** 8-week sprint plan (2-week sprints × 4)

---

## 1. Team & Roles

| Role | Responsibility |
|------|---------------|
| Mobile Developer (Flutter) | All screens, navigation, Riverpod providers, SQLite integration |
| Voice/ML Engineer (can be same dev) | Vosk integration, fuzzy matching pipeline, RecognitionService |
| UI Designer | Figma designs, component library, handoff |
| QA | Manual + automated testing, device matrix |
| Product Owner | Backlog grooming, acceptance criteria |

*For a solo developer: estimate 1.5x the sprint timelines.*

---

## 2. Pre-Sprint: Foundation Week (Week 0)

**Goal:** Repo, tooling, and design system ready before Sprint 1.

| Task | Owner | Est. |
|------|-------|------|
| Initialize Flutter project (`flutter create vani`) | Dev | 2h |
| Configure GitHub Actions CI (`flutter analyze` + `flutter test` on PR) | Dev | 3h |
| Install core dependencies (sqflite, riverpod, just_audio, flutter_local_notifications, vosk_flutter_service) | Dev | 2h |
| Create Figma project + import color/type tokens | Designer | 1 day |
| Set up folder structure (screens/, widgets/, services/, providers/, db/) | Dev | 1h |
| Write CLAUDE.md context file for project | Dev | 1h |

---

## 3. Sprint 1 — Core Data + Mantra Library UI (Weeks 1–2)

**Goal:** User can add, edit, delete mantras. Data persists correctly.

### 3.1 Database Layer

| Task | Est. |
|------|------|
| Implement `db/migrations.dart` with migration runner | 4h |
| Create `mantras` and `sessions` tables (migration 001) | 2h |
| Write `MantraRepository` (CRUD functions wrapping sqflite) | 6h |
| Write unit tests for MantraRepository (flutter_test) | 4h |

### 3.2 State Management

| Task | Est. |
|------|------|
| Implement `mantraProvider` (Riverpod) with loadMantras, addMantra, updateMantra, deleteMantra | 5h |
| Implement `preferencesProvider` with shared_preferences persistence | 3h |

### 3.3 Screens

| Task | Est. |
|------|------|
| Home Screen — mantra list, empty state | 6h |
| Add/Edit Mantra Screen — form, validation, Devanagari keyboard support | 8h |
| Long-press bottom sheet (Edit / Delete) | 3h |
| Navigation setup (go_router) | 3h |

### 3.4 Design

| Task | Est. |
|------|------|
| Finalize Home Screen + Add/Edit Mantra designs | 2 days |
| Component library: MantraCard, Buttons, Inputs, Typography | 2 days |

**Sprint 1 Deliverable:** Working mantra library. User can create "Gayatri Mantra, 108x" and see it in the list.

**Acceptance Criteria:**
- [ ] Add mantra → appears in list
- [ ] Edit mantra → updates in list and SQLite
- [ ] Delete mantra → removed from list and SQLite
- [ ] App relaunch → data persists
- [ ] Devanagari text renders correctly in Noto Serif Devanagari (Flutter font asset bundling)

---

## 4. Sprint 2 — Voice Detection Pipeline (Weeks 3–4)

**Goal:** App can listen to a spoken mantra and detect a match.

### 4.1 Vosk Integration

| Task | Est. |
|------|------|
| Install and configure `vosk_flutter_service` (pub.dev) | 5h |
| Implement first-launch model download using built-in model loader with progress UI | 5h |
| Implement `VoiceService` (Dart) — start/stop listening, stream partial results via `speechService.onPartial()` | 8h |
| Handle microphone permission request flow (pre-prompt screen, using `permission_handler`) | 3h |
| Android Foreground Service setup via `flutter_foreground_task` (keeps session alive when screen off) | 5h |

### 4.2 Fuzzy Matching Engine

| Task | Est. |
|------|------|
| Add `string_similarity` Dart package or implement Jaro-Winkler in Dart | 2h |
| Implement `normalizeText()` — lowercase, strip punctuation, Devanagari→Latin transliteration using `transliterate` package | 6h |
| Implement `MatchService` (Dart) — matchScore calculation, threshold gate, 1.5s cooldown | 5h |
| Unit tests for MatchService (flutter_test, test with real mantra examples) | 5h |

### 4.3 Test Recitation Feature

| Task | Est. |
|------|------|
| Add "Test Recitation" button to Add/Edit Mantra screen | 3h |
| 10-second listening UI with real-time transcript display | 4h |
| Show match score after test | 2h |

**Sprint 2 Deliverable:** Developer can open the test screen, recite the Gayatri Mantra, and see it detected with > 80% match score.

**Acceptance Criteria:**
- [ ] VoiceService starts/stops cleanly without memory leaks
- [ ] Normalizer correctly converts common Devanagari mantras to Latin
- [ ] Gayatri Mantra detected with ≥ 80% confidence in quiet room
- [ ] 1.5s cooldown prevents double-counting
- [ ] Microphone permission denied → graceful fallback screen

---

## 5. Sprint 3 — Active Session + Completion (Weeks 5–6)

**Goal:** Full session flow working end-to-end.

### 5.1 Session State

| Task | Est. |
|------|------|
| Implement `sessionProvider` (Riverpod) — startSession, incrementCount, pauseSession, resumeSession, endSession | 8h |
| Implement `SessionRepository.dart` — insert session on start, update on end | 4h |
| Implement session timer (elapsed time tracking, pause-aware, using Dart `Timer`) | 3h |

### 5.2 Screens

| Task | Est. |
|------|------|
| Pre-Session Screen | 3h |
| Active Session Screen — count ring, progress bar, listening indicator | 10h |
| Count ring animation (Flutter `CustomPainter` + `AnimationController` circular progress) | 6h |
| Listening indicator animation (pulsing mic, waveform bars) | 4h |
| Manual count button (`+ Count Manually`) | 2h |
| Pause Screen | 2h |
| Completion Screen with gold animation | 5h |

### 5.3 Completion Alert

| Task | Est. |
|------|------|
| Completion sound playback (`just_audio`) — bell, conch, om | 4h |
| Haptics on each count + completion (`HapticFeedback.lightImpact()` / `.heavyImpact()`) | 2h |
| Local push notification for background completion (`flutter_local_notifications`) | 4h |
| Screen wake lock (`wakelock_plus` package) | 1h |

### 5.4 Edge Cases

| Task | Est. |
|------|------|
| Phone call interruption → auto-pause handler (AppState listener) | 3h |
| Low battery warning toast | 2h |
| Session recovery if app killed mid-session | 4h |

**Sprint 3 Deliverable:** Complete a full session — start → speak 108 times → hear bell → see completion screen.

**Acceptance Criteria:**
- [ ] Count ring animates on each detection
- [ ] At count 108, bell plays + haptic fires + completion screen appears
- [ ] Pause correctly stops timer and listening
- [ ] Resume correctly restarts from saved count
- [ ] Session data saved to SQLite on completion
- [ ] Background local notification fires when session completes with screen off

---

## 6. Sprint 4 — Polish, History, Settings, QA (Weeks 7–8)

**Goal:** App is Play Store ready.

### 6.1 History & Settings

| Task | Est. |
|------|------|
| History Screen — grouped by date, with mantra name, count, status | 6h |
| Settings Screen — all preferences UI | 5h |
| Wire preferences to actual behaviour (sound, haptics, sensitivity) | 4h |
| Language toggle (EN / HI) — i18n setup with Flutter's `intl` + ARB files | 6h |

### 6.2 Onboarding

| Task | Est. |
|------|------|
| 3-card onboarding flow (first launch only) | 5h |
| Permissions screen within onboarding | 2h |

### 6.3 Design Polish

| Task | Est. |
|------|------|
| Empty states (home, history) | 3h |
| Error states and toast notifications | 3h |
| Loading states (Vosk model download) | 2h |
| Final typography pass (ensure all Devanagari fonts load correctly) | 2h |

### 6.4 QA & Testing

| Task | Est. |
|------|------|
| Device matrix testing: Samsung Galaxy A-series, Pixel, OnePlus | 2 days |
| Voice detection accuracy testing with 5 different users and 3 different mantras | 1 day |
| Battery drain test (30-min session on mid-range device) | 3h |
| Performance profiling (Flipper) — memory, CPU during session | 4h |
| Crash reporting setup (`sentry_flutter`) | 2h |
| Accessibility audit (TalkBack walkthrough) | 3h |

### 6.5 Play Store Prep

| Task | Est. |
|------|------|
| App icon (adaptive icon for Android) + splash screen | Designer: 4h |
| Play Store listing — description, screenshots (6 screens), feature graphic | 4h |
| Privacy Policy page (hosted or in-app) | 2h |
| EAS production build + internal testing track | 2h |
| Submit to Play Store for review | 1h |

**Sprint 4 Deliverable:** App submitted to Play Store internal testing track.

**Acceptance Criteria:**
- [ ] All core flows pass QA checklist
- [ ] 0 P0 crashes in 2-hour QA session
- [ ] Voice accuracy ≥ 85% in quiet environment across 3 testers
- [ ] Battery drain ≤ 8% in 30-min session
- [ ] Play Store listing complete with all assets

---

## 7. Sprint Summary

| Sprint | Weeks | Focus | Key Deliverable |
|--------|-------|-------|----------------|
| 0 (Setup) | Week 0 | Repo + tooling | Empty running project |
| 1 | Weeks 1–2 | Data + Mantra Library | Working library with persistence |
| 2 | Weeks 3–4 | Voice Detection | Mantra detection in test screen |
| 3 | Weeks 5–6 | Session Flow + Completion | End-to-end session works |
| 4 | Weeks 7–8 | Polish + QA + Launch | Play Store submission |

---

## 8. Technical Dependencies & Installation Order

```bash
# 1. Create Flutter project
flutter create vani
cd vani

# 2. Add to pubspec.yaml dependencies:

# Navigation
go_router: ^14.0.0

# Storage
sqflite: ^2.3.0
path: ^1.9.0
shared_preferences: ^2.2.0

# State management
flutter_riverpod: ^2.5.0
riverpod_annotation: ^2.3.0

# Audio
just_audio: ^0.9.36

# Voice recognition (offline, on-device)
vosk_flutter_service: ^0.0.5

# Permissions
permission_handler: ^11.3.0

# Haptics (built-in Flutter — no package needed)
# HapticFeedback.lightImpact() is part of flutter/services.dart

# Notifications
flutter_local_notifications: ^17.0.0

# Wake lock
wakelock_plus: ^1.1.4

# Background session (foreground service)
flutter_foreground_task: ^8.0.0

# String matching
string_similarity: ^2.1.1

# i18n
intl: ^0.19.0
# (use flutter gen-l10n with .arb files)

# Error monitoring
sentry_flutter: ^8.0.0

# Then run:
flutter pub get
```

---

## 9. Definition of Done

A feature is **done** when:

1. Code is merged to `main` via reviewed PR
2. Unit tests written and passing
3. Screen matches Figma design (< 5% deviation)
4. Tested on physical Android device (not emulator only)
5. No new Dart analysis errors (`flutter analyze` clean)
6. No new lint warnings (`dart fix --dry-run` clean)

---

## 10. Risk Mitigation Actions

| Risk | Sprint | Action |
|------|--------|--------|
| Vosk model too large to bundle | Sprint 2 | Test bundled vs. download-on-first-launch; set 60MB threshold |
| Sanskrit detection accuracy too low | Sprint 2 | Lower threshold to 0.70 + allow manual count fallback; user education |
| vosk_flutter_service plugin issues | Sprint 2 | Evaluate direct platform-channel native wrapper as fallback; budget 1 extra week |
| Play Store rejection (microphone permission) | Sprint 4 | Include detailed permission rationale text per Google policy |

---

## 11. Post-Launch Roadmap (v2+)

| Feature | Priority | Notes |
|---------|----------|-------|
| iOS support | P0 | Flutter → same codebase, minimal porting effort |
| Pre-loaded mantra database (50+ mantras) | P1 | Content creation + Devanagari QA |
| Cloud sync (multi-device) | P1 | FastAPI + PostgreSQL backend |
| Pronunciation feedback (score your recitation) | P2 | Requires phoneme-level comparison |
| Mala/bead counter mode (tap instead of voice) | P2 | Quick add, no voice needed |
| Widget (home screen count display) | P3 | Android widget API |
| Apple Watch companion | P3 | Post iOS launch |
