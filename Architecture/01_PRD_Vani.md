# Product Requirements Document (PRD)
## Vani — Voice-Aware Mantra & Shlok Counter App

**Version:** 1.0  
**Date:** June 2026  
**Author:** Product Team  
**Status:** Draft

---

## 1. Overview

### 1.1 Product Summary

Vani is a mobile application designed for Hindu devotees who recite mantras and shlokas as part of daily spiritual practice (sadhana). The app uses on-device voice recognition to automatically detect each recitation and increment a count — removing the cognitive burden of manually tracking repetitions so the user can remain fully immersed in devotion.

### 1.2 Problem Statement

During mantra or shlok recitation, practitioners must repeat specific texts a fixed number of times (e.g., 108, 21, 11, 5, 3). Simultaneously tracking count while maintaining concentration breaks meditative focus. Physical counters (mala/rosary beads) exist but require hands and are not always available or practical during longer sessions.

### 1.3 Vision

"Let technology hold the count so your mind can hold the mantra."

---

## 2. Goals & Success Metrics

### 2.1 Goals

| # | Goal |
|---|------|
| G1 | Allow users to save custom mantras and shlokas with their repeat targets |
| G2 | Automatically detect voice recitation and increment counter accurately |
| G3 | Alert the user (audio + vibration) on completing the target count |
| G4 | Provide a distraction-free, spiritually appropriate UI |
| G5 | Work fully offline — no internet required during prayer |

### 2.2 Success Metrics

| Metric | Target (3 months post-launch) |
|--------|-------------------------------|
| Daily Active Users (DAU) | 5,000+ |
| Session completion rate | ≥ 80% (started → target reached) |
| Voice detection accuracy | ≥ 90% per recitation |
| App Store rating | ≥ 4.5 stars |
| Crash-free sessions | ≥ 99.5% |

---

## 3. Target Users

### 3.1 Primary Persona — Daily Devotee

- Age: 30–70
- Tech comfort: Moderate (uses WhatsApp, YouTube)
- Recites 1–5 mantras/shlokas daily, often early morning
- Uses mala beads today but finds them cumbersome
- Speaks Hindi, Gujarati, Sanskrit (mantra language)

### 3.2 Secondary Persona — Spiritual Learner

- Age: 18–35
- Tech comfort: High
- Learning new mantras; wants help tracking and verifying recitation
- May use the app to validate pronunciation over time

### 3.3 Out of Scope Users

- Non-Hindu religious practitioners (v1 only supports Devanagari/Sanskrit text)
- Users with significant hearing impairments (microphone is core input)

---

## 4. Core Features (v1.0)

### F1 — Mantra Library (User-Managed)

- Users can create, edit, and delete mantra/shlok entries
- Each entry includes: Name, Full Text (Devanagari or Roman), Target Count (preset or custom)
- Preset counts: 3, 5, 7, 11, 21, 51, 108, 1008
- Custom count: free number entry
- Entries persist locally

### F2 — Voice Detection & Auto-Count

- On starting a session, the app activates the microphone
- Uses on-device speech recognition to listen for the mantra text
- On detecting a match (fuzzy match ≥ 85% similarity), the count increments by 1
- Visual feedback: count number updates live on screen
- Haptic pulse on each successful detection (optional, togglable)

### F3 — Session Screen

- Full-screen minimalist view during active recitation
- Shows: Mantra name, current count, remaining count, progress ring/bar
- "Pause" and "Stop" controls accessible but non-intrusive
- Screen stays awake during active session

### F4 — Completion Alert

- On reaching the target count:
  - Plays an auspicious completion sound (bell/conch/OM tone — user-selectable)
  - Vibrates the device
  - Shows a completion screen with total time, date, and mantra name
- Option to repeat the same session again

### F5 — Session History

- Logs all completed and partial sessions
- Shows: mantra name, date, target, achieved count, duration
- Simple flat list, scrollable

### F6 — Settings

- Completion sound selector (Bell, Conch, OM, Silent)
- Haptic feedback toggle
- Language preference (Hindi UI / English UI)
- Microphone sensitivity adjustment (Low / Medium / High)
- Screen wake lock toggle

---

## 5. Non-Functional Requirements

| Category | Requirement |
|----------|-------------|
| Performance | Voice detection latency ≤ 1.5 seconds after speech ends |
| Offline | 100% core functionality available without internet |
| Privacy | No audio is recorded or transmitted; all processing on-device |
| Platform | Android (v1), iOS (v2 roadmap) |
| Accessibility | Large-text mode, high contrast mode support |
| Battery | Session of 30 mins must not drain > 8% battery |

---

## 6. Out of Scope (v1)

- Cloud sync or backup of mantra library
- Social/sharing features
- Pronunciation scoring or feedback
- iOS support
- Pre-loaded mantra database (user must type their own)
- Multi-language TTS read-along

---

## 7. Assumptions & Dependencies

- Android devices support the `SpeechRecognizer` API or Vosk on-device model
- Users can read/type the mantra text they wish to use
- Target audience has Android 8.0+ devices
- Microphone permission will be granted by the user

---

## 8. Risks

| Risk | Likelihood | Impact | Mitigation |
|------|-----------|--------|------------|
| Voice recognition inaccurate for Sanskrit | High | High | Use fuzzy matching + phoneme normalization; allow manual count tap |
| Background noise in home environment | Medium | Medium | Noise gate threshold setting |
| Users don't type mantra correctly | Medium | Medium | Provide a "test recitation" mode before session starts |
| Microphone permission denied | Low | High | Clear permission rationale in onboarding |

---

## 9. Release Milestones

| Milestone | Target |
|-----------|--------|
| MVP (core F1–F4) | Sprint 5 (10 weeks) |
| Beta with F5–F6 | Sprint 7 (14 weeks) |
| Play Store Launch | Sprint 8 (16 weeks) |
| iOS port start | Post-launch |
