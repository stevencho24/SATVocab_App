# Share & Achievements Feature — Play With Me

Branch: `feature/share-card`. Built by Emre (July 2026) as the first of the
pre-Aug-17 features (sharing → reminders → streaks). This folder is a
self-contained docs bundle — point your AI assistant at `docs/share-feature/`
and it will have the full concept, reasoning, and architecture.

## What it is

A **general achievement/celebration system**: when a student accomplishes
something (finishes a day, hits a streak, masters N words), the app plays a
full-screen celebration — confetti over a theme-color gradient, a photocard
springs in — and the card can be shared to iMessage/Instagram/parents.

The card is a K-pop-photocard-style keepsake: week theme photo (or a
mesh-gradient + emblem artwork), a big headline ("DAY 9", "30-DAY STREAK"),
one context line, and the streak count. Deliberately minimal text.

**Hard constraint honored throughout: fully offline.** The card is rendered
on-device (SwiftUI `ImageRenderer` → PNG); the app makes zero network calls.
Sharing hands the PNG to the OS share sheet — connectivity only matters
inside Messages/Instagram after the user hits send.

## How to play (2 minutes)

1. Open `SATVocabApp.xcodeproj`, run on any simulator (iOS 18.5+).
2. On the home page, tap the purple **"Share demo"** pill (bottom-right).
3. The **Shareables demo** gallery lists 11 sample achievements — tap any
   row to play its full-screen celebration. Try "Coupon unlocked",
   "30-day streak", and "Monthly recap (calendar)".
4. The **real** flow: complete any lesson's exercises → completion screen →
   "Share your win". (Debug mode via Me tab unlocks tapping any day.)
5. The calendar widget also lives in the **Me tab** ("Your Progress") with
   real data — it fills in as you complete lessons.

Launch arguments (for screenshots/AI-driven testing):
- `-shareCardDemo` — auto-opens the gallery
- `-demoAchievement <0–10>` — jumps straight to one card's celebration

Everything demo-related is marked `DEMO ONLY` in code and must be removed
before release.

## Feedback we want

1. **Feel**: does the celebration feel rewarding or annoying after every
   lesson? Should it be every day, or only milestones?
2. **Card look**: photocard direction ok? What would make a 9th grader
   actually post this? (Stickers? Frames? Fonts?)
3. **Achievement set**: see `ACHIEVEMENTS.md` — which should ship for the
   fall class, which are noise?
4. **Calendar**: is Me-tab the right home, or should it live on the
   homepage/prizes tab?
5. **Naming/copy**: all card copy is placeholder-quality — improve freely.

## Known gaps (intentional, not bugs)

- Direct "Share to Instagram Story" button is hidden until a free **Meta app
  ID** is registered (see `ARCHITECTURE.md` § Instagram) — the system share
  sheet covers Instagram meanwhile. Can't be tested in the simulator either
  way (no Instagram app).
- Only the **day-complete** achievement is triggered by real gameplay so far;
  the others exist as cards + factories awaiting trigger wiring (mostly
  one-liners — see `ACHIEVEMENTS.md` status column).
- "Perfect lesson" needs a small mistake-counter added to `ExerciseView`
  (`correctCount` always equals the total by completion, by design).
- Lesson audio in this branch may be silent 1-second placeholders (the real
  WAVs are gitignored — ask Emre/Steven for the audio set).
