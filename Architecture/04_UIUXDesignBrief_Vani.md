# UI/UX Design Brief
## Vani — Voice-Aware Mantra & Shlok Counter App

**Version:** 1.0  
**Date:** June 2026  
**For:** UI Designer / Design System Setup

---

## 1. Design Philosophy

Vani is used during moments of spiritual focus — early morning prayer, meditative recitation, daily sadhana. The UI must feel:

- **Calm and sacred** — not like a productivity app or game
- **Trustworthy** — the user needs to trust the count implicitly
- **Distraction-free** — maximum information, minimum clutter
- **Respectful of tradition** — visual language drawn from Indian spiritual aesthetics, not Western minimalism alone

The screen during active recitation should feel like holding a mala — the tool disappears; only the practice remains.

---

## 2. Visual Identity

### 2.1 Colour Palette

| Token | Hex | Usage |
|-------|-----|-------|
| `primary` | `#B8621A` | CTAs, active indicators, progress ring |
| `primary-soft` | `#F5E6D3` | Card backgrounds, hover states |
| `accent-gold` | `#C9922A` | Completion screen, success states |
| `bg-cream` | `#FDFAF5` | App background (warm off-white, not sterile) |
| `bg-card` | `#FFFFFF` | Card surface |
| `text-primary` | `#1A1208` | Headings and primary text |
| `text-secondary` | `#6B5B45` | Sub-labels, timestamps |
| `text-muted` | `#A8967A` | Placeholders, disabled states |
| `success` | `#3D7A4B` | Completed sessions, checkmarks |
| `error` | `#B03030` | Errors, warnings |
| `border` | `#E8DDD0` | Card and input borders |

Rationale: Saffron/ochre (#B8621A) is the sacred colour of Hindu spirituality. The warm cream background evokes handmade paper and natural materials. Avoid cold blues, greys, and neons.

### 2.2 Typography

| Role | Font | Size | Weight |
|------|------|------|--------|
| App name / large headings | Noto Serif Devanagari | 28–32sp | Bold |
| Mantra text display | Noto Serif Devanagari | 16–18sp | Regular |
| Counter number | Noto Sans (numerals) | 72–96sp | Light/Thin |
| Body / UI labels | Noto Sans | 14–16sp | Regular |
| Caption / timestamps | Noto Sans | 12sp | Regular |

Use `Noto Serif Devanagari` for any Sanskrit/Hindi text — it renders Devanagari ligatures correctly and feels traditional without being ornate. Use `Noto Sans` for all UI chrome (labels, buttons, numbers).

### 2.3 Iconography

- Style: Outlined icons, 2px stroke, rounded corners
- Source: Material Symbols (Outlined variant) — universally available on Android
- Sacred symbols: Use Unicode directly — ॐ (U+0950), 🙏 emoji sparingly only on completion screen
- Do NOT use 3D icons, gradients on icons, or drop shadows

### 2.4 Elevation & Shadows

- Minimal elevation model
- Cards: `elevation: 2` (very subtle shadow, warm tint)
- Bottom sheets: `elevation: 8`
- No floating action buttons with heavy shadows
- No neumorphism or glassmorphism

---

## 3. Component Specifications

### 3.1 Mantra Card (Home Screen)

```
┌─────────────────────────────────────────┐
│  Gayatri Mantra              ·  108×    │  ← Name (Noto Serif, 16sp Bold)
│  ॐ भूर्भुव: स्व: तत्सवि...             │  ← Preview (Noto Serif, 13sp, muted)
│  ✓ Completed Today  6:12 AM             │  ← Status (12sp, success green / muted)
└─────────────────────────────────────────┘
```

- Border radius: 12dp
- Background: `#FFFFFF`
- Border: 1px `#E8DDD0`
- Left accent bar: 4px `#B8621A` (only on cards with active session)
- Padding: 16dp all sides
- Touch ripple: warm orange tint

### 3.2 Count Ring (Active Session)

- Large circular progress indicator (outer: full circle in muted, inner: arc in primary)
- Center: large count number (72sp, Noto Sans Thin)
- Below number: "X remaining" in 14sp, text-secondary
- Animation: arc fills clockwise, smooth 300ms ease on each increment
- On completion (100%): ring pulses gold × 3, then holds gold colour

### 3.3 Progress Bar (Active Session)

- Thin bar (6dp height), below the ring
- Fill: `#B8621A`, background: `#E8DDD0`
- Rounded ends
- Animates on each count increment (smooth fill)
- Percentage label at right end (14sp)

### 3.4 Primary Button

```
Background:    #B8621A
Text:          #FFFFFF, 16sp, Medium weight
Border radius: 12dp
Height:        52dp
Padding:       16dp horizontal
Press state:   darken 10% + scale 0.97
Shadow:        none (flat)
```

### 3.5 Secondary Button

```
Background:    transparent
Border:        1.5px #B8621A
Text:          #B8621A, 16sp, Medium weight
Border radius: 12dp
Height:        52dp
```

### 3.6 Text Input

```
Background:    #FDFAF5
Border:        1.5px #E8DDD0 (focus: #B8621A)
Border radius: 10dp
Font:          Noto Serif Devanagari, 15sp (mantra field)
               Noto Sans, 15sp (name field)
Padding:       14dp horizontal, 12dp vertical
```

### 3.7 Bottom Sheets (Edit/Delete)

- Handle bar at top (40×4dp, rounded, `#E8DDD0`)
- White background
- Options: "Edit", "Delete" with icons
- "Delete" in error red
- Tap outside → dismiss

---

## 4. Screen Design Specifications

### 4.1 Home Screen

**Top Bar:**
- Left: ॐ symbol + "Vani" (Noto Serif, 20sp Bold, `text-primary`)
- Right: `+` icon button (24dp, `primary`)

**Body:**
- `FlatList` of mantra cards, 12dp gap between cards
- Padding: 16dp horizontal, 12dp top

**Bottom:**
- Two ghost-style text buttons: "History" (left) | "Settings" (right)
- No traditional tab bar — keep it clean and minimal

### 4.2 Active Session Screen

**This screen is the heart of the app. Design it with maximum reverence.**

- Background: `#FDFAF5` (full warm cream)
- Top: Mantra name centred (18sp Bold) + Pause `‖` and Stop `✕` icons top-right
- Centre: Count ring (220dp diameter) — dominates the screen
- Below ring: Progress bar (full width, 16dp margins)
- Below bar: Listening indicator — subtle pulsing microphone icon + "Listening..." (animated)
- Bottom portion: Scrollable mantra text for reference (Noto Serif, 15sp, text-secondary)
- Manual count button: small, outlined, bottom-centre ("+ Count Manually")

**Listening Indicator Animation:**
- Microphone icon: pulses scale 1.0→1.08→1.0, every 1.2s, only when active
- Waveform bars (3 bars): animate amplitude randomly when voice detected
- When not speaking: bars flat at minimum height

### 4.3 Completion Screen

**Tone: Celebratory but serene. Not gamified.**

- Background: soft gold gradient `#FDF8EC → #FAF0D5`
- Large 🙏 emoji centred (64dp)
- "Jai Shree Ram!" in Noto Serif, 24sp Bold, `#1A1208`
- "Session Complete" in 16sp Regular, `text-secondary`
- White card with session stats (mantra, count, time, date)
- Two buttons: "Repeat Session" (primary), "Back to Library" (secondary)

### 4.4 Onboarding

- Full-screen illustrated cards (3 total)
- Illustrations: simple flat line art in saffron + cream palette
- Dot indicators at bottom
- "Skip" option top-right from card 1

---

## 5. Motion & Animation

| Event | Animation |
|-------|-----------|
| Count increment | Ring arc extends (300ms ease-out) + number flip (100ms scale) |
| Session complete | Ring pulses gold × 3 (600ms each) → completion screen transition |
| Screen transition | Slide up (bottom sheets), fade (main screens) |
| Listening pulse | Microphone icon scale 1.0→1.08, 1.2s loop |
| Card press | Scale 0.98, 100ms |

All animations respect `prefers-reduced-motion` / Android accessibility animation scale.

---

## 6. Accessibility

- Minimum touch target: 44×44dp
- All interactive elements have content descriptions for TalkBack
- Colour contrast: all text meets WCAG AA (4.5:1 minimum)
- Large text mode: tested up to 200% font scale
- High contrast mode: increase border weights to 2px, darken shadows

---

## 7. Dark Mode (v2 Roadmap)

Not in v1. Plan tokens now:

| Light Token | Dark Value |
|------------|------------|
| `bg-cream` | `#1A1410` |
| `bg-card` | `#231E18` |
| `text-primary` | `#F5EDE0` |
| `primary` | `#D4752A` |

---

## 8. Empty States

| Screen | Empty State |
|--------|-------------|
| Home (no mantras) | Centred illustration of mala + text "Add your first mantra" + primary CTA |
| History (no sessions) | Centred icon of calendar + "No sessions yet. Start your first session." |

---

## 9. Design File Structure (Figma)

```
Vani/
  ├── 🎨 Foundations/
  │   ├── Colors
  │   ├── Typography
  │   └── Icons
  ├── 🧩 Components/
  │   ├── MantraCard
  │   ├── CountRing
  │   ├── Buttons
  │   ├── Inputs
  │   └── Sheets
  └── 📱 Screens/
      ├── Onboarding
      ├── Home
      ├── Add-Edit Mantra
      ├── Pre-Session
      ├── Active Session
      ├── Pause
      ├── Completion
      ├── History
      └── Settings
```

---

## 10. Design Deliverables Checklist

- [ ] Figma component library with all tokens
- [ ] All 9 screens at 390×844 (iPhone 14 base) + 360×800 (Android base)
- [ ] Active Session screen in landscape variant
- [ ] Prototype: Home → Pre-Session → Active → Completion flow (clickable)
- [ ] Handoff annotations on spacing, fonts, colours for each screen
- [ ] Export: all icons as SVG, all illustrations as 1x/2x/3x PNG
