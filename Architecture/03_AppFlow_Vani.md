# App Flow Document
## Vani — Voice-Aware Mantra & Shlok Counter App

**Version:** 1.0  
**Date:** June 2026

---

## 1. High-Level User Journey

```
Install App
    │
    ▼
Onboarding (first launch only)
    │
    ▼
Home Screen — Mantra Library
    │
    ├──► Add / Edit Mantra
    │
    ├──► Tap Mantra → Pre-Session Screen
    │                       │
    │                       ▼
    │               Active Session Screen ◄──── (Resume from pause)
    │                       │
    │              ┌────────┴────────┐
    │           Pause             Completed
    │              │                │
    │         Pause Screen    Completion Screen
    │              │                │
    │         Resume/Stop      Repeat / Done
    │              │                │
    │              └────────┬───────┘
    │                       │ Stop
    │                       ▼
    │               Session Summary
    │                       │
    │                       ▼
    └──────────────── Home Screen
    │
    ├──► History Screen
    │
    └──► Settings Screen
```

---

## 2. Screen-by-Screen Flows

---

### 2.1 Onboarding (First Launch Only)

**Screens:** 3 swipeable cards + permissions

```
Card 1: Welcome
  "Vani — Chant. Count. Complete."
  [Illustrated: hands in prayer + phone]

Card 2: How It Works
  "Speak your mantra. We listen and count automatically."
  [Illustrated: speech waveform → counter]

Card 3: Privacy Promise
  "Your voice never leaves your phone. Everything works offline."
  [Illustrated: lock + phone]

Permissions Screen:
  ┌─────────────────────────────────┐
  │  To count your recitations we   │
  │  need access to your microphone │
  │                                 │
  │  [Allow Microphone Access]      │
  │  [Maybe Later]                  │
  └─────────────────────────────────┘

→ After permissions: Navigate to Home Screen
→ "Maybe Later": Navigate to Home Screen (session start will re-prompt)
```

---

### 2.2 Home Screen — Mantra Library

**State A: Empty Library**

```
┌─────────────────────────────────┐
│  🕉️  Vani                │
│                                 │
│  ┌───────────────────────────┐  │
│  │  No mantras yet.          │  │
│  │  Add your first mantra    │  │
│  │  to get started.          │  │
│  └───────────────────────────┘  │
│                                 │
│         [ + Add Mantra ]        │
│                                 │
│  History    [⚙ Settings]        │
└─────────────────────────────────┘
```

**State B: With Mantras**

```
┌─────────────────────────────────┐
│  🕉️  Vani         [+ Add] │
│                                 │
│  ┌───────────────────────────┐  │
│  │  Gayatri Mantra      108x │  │
│  │  Last: Today 6:12 AM  ✓  │  │
│  └───────────────────────────┘  │
│                                 │
│  ┌───────────────────────────┐  │
│  │  Om Namah Shivaya     21x │  │
│  │  Last: Yesterday      ✓  │  │
│  └───────────────────────────┘  │
│                                 │
│  ┌───────────────────────────┐  │
│  │  Mahamrityunjaya     108x │  │
│  │  Never completed          │  │
│  └───────────────────────────┘  │
│                                 │
│  [History]          [⚙ Settings] │
└─────────────────────────────────┘
```

**Actions:**
- Tap card → Pre-Session Screen
- Long-press card → Edit / Delete sheet
- Tap `+ Add` → Add Mantra Screen

---

### 2.3 Add / Edit Mantra Screen

```
┌─────────────────────────────────┐
│  ← Add Mantra                   │
│                                 │
│  Mantra Name                    │
│  ┌───────────────────────────┐  │
│  │  e.g. Gayatri Mantra      │  │
│  └───────────────────────────┘  │
│                                 │
│  Mantra Text                    │
│  ┌───────────────────────────┐  │
│  │  ॐ भूर्भुव: स्व:          │  │
│  │  तत्सवितुर्वरेण्यं...     │  │
│  │                           │  │
│  └───────────────────────────┘  │
│  (Supports Devanagari & Roman)  │
│                                 │
│  Repeat Count                   │
│  [ 3 ][ 5 ][ 11 ][ 21 ]        │
│  [ 51 ][108][1008][Custom]      │
│                                 │
│  ┌── Custom ──────────────────┐ │
│  │  Enter number: [    ]      │ │
│  └────────────────────────────┘ │
│                                 │
│  [ Test Recitation 🎙️ ]         │
│                                 │
│       [ Save Mantra ]           │
└─────────────────────────────────┘
```

**"Test Recitation" Flow:**
- App listens for 10 seconds
- Shows detected text in real-time
- Shows match score vs. saved text
- Helps user confirm the recognizer will work for their mantra

---

### 2.4 Pre-Session Screen

```
┌─────────────────────────────────┐
│  ←  Gayatri Mantra              │
│                                 │
│  ┌───────────────────────────┐  │
│  │  ॐ भूर्भुव: स्व:          │  │
│  │  तत्सवितुर्वरेण्यं...     │  │
│  └───────────────────────────┘  │
│                                 │
│  Target: 108 repetitions        │
│                                 │
│  🎙️ Microphone: Ready           │
│  🔊 Completion: Bell tone       │
│                                 │
│  ─────────────────────────────  │
│                                 │
│       [ ▶ Start Session ]       │
│                                 │
│       [ ✎ Edit Mantra ]         │
└─────────────────────────────────┘
```

**Actions:**
- Tap Start → Active Session Screen
- Tap Edit → Edit Mantra Screen (pre-filled)

---

### 2.5 Active Session Screen

```
┌─────────────────────────────────┐
│  Gayatri Mantra          [‖ ✕]  │
│                                 │
│          ╭──────────╮           │
│          │          │           │
│          │    43    │           │
│          │          │           │
│          ╰──────────╯           │
│                                 │
│        65 remaining             │
│                                 │
│  ████████████░░░░░░░░░  40%     │
│                                 │
│  🎙️ Listening...                │
│                                 │
│  ─────────────────────────────  │
│                                 │
│  ॐ भूर्भुव: स्व:                │
│  तत्सवितुर्वरेण्यं भर्गो...    │
│  (mantra text scroll reference) │
│                                 │
│  [ + Manual Count ]             │
└─────────────────────────────────┘
```

**Behaviors:**
- `‖` → Pause Session (pause screen)
- `✕` → End Session (confirmation dialog)
- `+ Manual Count` → Fallback for when voice is not working
- Screen stays awake (wake lock active)
- Haptic pulse on each successful count
- Circular progress ring animates as count increases

---

### 2.6 Pause Screen

```
┌─────────────────────────────────┐
│         Session Paused          │
│                                 │
│  Gayatri Mantra                 │
│  43 of 108 completed            │
│                                 │
│  Elapsed: 12:34                 │
│                                 │
│     [ ▶ Resume Session ]        │
│                                 │
│     [ ✕ End Session ]           │
└─────────────────────────────────┘
```

---

### 2.7 Completion Screen

```
┌─────────────────────────────────┐
│                                 │
│          🙏                     │
│                                 │
│      Jai Shree Ram!             │
│   Session Complete              │
│                                 │
│  ┌───────────────────────────┐  │
│  │  Gayatri Mantra           │  │
│  │  108 / 108 ✓              │  │
│  │  Duration: 28 min 14 sec  │  │
│  │  Date: Jun 12, 2026       │  │
│  └───────────────────────────┘  │
│                                 │
│  [ 🔁 Repeat Session ]          │
│                                 │
│  [ ← Back to Library ]          │
│                                 │
└─────────────────────────────────┘
```

---

### 2.8 Session History Screen

```
┌─────────────────────────────────┐
│  ←  Session History             │
│                                 │
│  Today                          │
│  ┌───────────────────────────┐  │
│  │ Gayatri Mantra  108/108✓  │  │
│  │ 6:12 AM · 28 min          │  │
│  └───────────────────────────┘  │
│                                 │
│  Yesterday                      │
│  ┌───────────────────────────┐  │
│  │ Om Namah Shivaya  21/21✓  │  │
│  │ 7:00 AM · 8 min           │  │
│  └───────────────────────────┘  │
│  ┌───────────────────────────┐  │
│  │ Mahamrityunjaya  62/108   │  │
│  │ 8:30 PM · 18 min  Partial │  │
│  └───────────────────────────┘  │
│                                 │
└─────────────────────────────────┘
```

---

### 2.9 Settings Screen

```
┌─────────────────────────────────┐
│  ←  Settings                    │
│                                 │
│  AUDIO                          │
│  Completion Sound               │
│  Bell ● | Conch | OM | Silent   │
│                                 │
│  FEEDBACK                       │
│  Haptic on each count   [ON ●]  │
│                                 │
│  RECOGNITION                    │
│  Mic Sensitivity                │
│  Low | Medium ● | High          │
│  Match Threshold      [80%]     │
│                                 │
│  DISPLAY                        │
│  Keep Screen On       [ON ●]    │
│  Language    English ● | हिंदी  │
│                                 │
│  ABOUT                          │
│  Version 1.0.0                  │
│  Privacy Policy                 │
│  Contact Us                     │
└─────────────────────────────────┘
```

---

## 3. Navigation Map

```
                    ┌──────────────────────┐
                    │   Onboarding (once)  │
                    └──────────┬───────────┘
                               │
                    ┌──────────▼───────────┐
              ┌────►│     Home Screen      │◄────┐
              │     └──┬──────────────┬────┘     │
              │        │              │           │
              │  ┌─────▼──────┐  ┌───▼──────┐   │
              │  │ Add/Edit   │  │ History  │   │
              │  │  Mantra    │  │ Screen   │   │
              │  └─────┬──────┘  └──────────┘   │
              │        │                         │
              │  ┌─────▼──────┐                  │
              │  │ Pre-Session │                  │
              │  │  Screen    │                  │
              │  └─────┬──────┘                  │
              │        │                         │
              │  ┌─────▼──────┐                  │
              │  │  Active    │                  │
              │  │  Session   │                  │
              │  └──┬───┬─────┘                  │
              │     │   │                        │
           Pause  Complete                       │
              │     │                            │
         ┌────▼─┐  ┌▼────────────┐              │
         │Pause │  │ Completion  │──────────────►│
         │Screen│  │   Screen    │
         └──┬───┘  └─────────────┘
            │
         Resume
            │
            └─────► Active Session
```

---

## 4. Edge Case Flows

### 4.1 Incoming Phone Call During Session

```
Active Session → Phone call received
    │
    ▼
Auto-Pause (session paused automatically)
    │
    ▼
Phone call ends
    │
    ▼
App returns to foreground → Pause Screen shown
    │
    ▼
User taps "Resume" → Active Session continues
```

### 4.2 Microphone Permission Not Granted

```
Start Session tapped
    │
    ▼
Permission check → DENIED
    │
    ▼
"Microphone Access Required" screen
  "Vani needs your microphone to hear
   your recitations. Please allow access."
  [ Open Settings ]    [ Use Manual Count Only ]
    │                           │
    ▼                           ▼
Device Settings            Active Session
                           (manual-only mode,
                            voice indicator hidden)
```

### 4.3 Low Battery Warning

```
Active Session running
    │
Battery drops below 10%
    │
    ▼
Non-blocking toast: "Battery low. Session will
continue but your phone may turn off soon."
```
