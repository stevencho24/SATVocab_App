# Reminders, Onboarding & Streak Freezes — Skeleton

Branch: `feature/reminders-onboarding` (stacked on `feature/share-card`).
**Status: SKELETON.** Everything is demoable but deliberately not wired into
the real app lifecycle — the goal is to feel the concept and agree on the
framework before hardening. Like `docs/share-feature/`, this folder is
written for AI-assisted review.

## Concept

Local notifications only — no server, fully offline (project constraint).
During onboarding the student picks up to **three daily reminder windows**
(morning / after school / evening). Reminders fire in those windows and
**stop for the day the moment the daily lesson is done**. **Streak freezes**
(a held consumable, Duolingo-style) auto-cover a missed day so the streak
survives; frozen days show as ❄️ on the streak calendar.

## How to demo

- Home page → **"Share demo"** pill → sections:
  - **Reminders & onboarding**: play the onboarding flow; open reminder
    settings (edit windows, see overlap warnings, fire a test notification
    in ~5s — tap Allow on the permission prompt)
  - **Streak freezes**: grant freezes / simulate a frozen yesterday, then
    look at the Me-tab calendar
- Launch arg `-demoOnboarding` plays the onboarding flow directly.

## Design decisions (the reasoning)

**Local, not push.** `UNUserNotificationCenter` needs zero infrastructure and
matches the no-backend constraint. Remote push (marketing blasts) would be a
separate project; starting local has no migration penalty.

**Rolling per-day schedule, not repeating triggers.** A repeating daily
trigger can't skip a single day, and "reminders cease once the requirement is
met" needs exactly that. So `ReminderScheduler.refresh` schedules each window
as individual notifications for the next 4 days, skipping today if today's
lesson is in `completedDays`. Production wiring = call `refresh` on app
launch, on `scenePhase.active`, and after `completeLesson()` (~3 lines,
intentionally not done yet).

**Overlap policy: coalesce, don't block.** Enabled windows under 90 minutes
apart → only the earliest fires (`ReminderPreferences.coalescedWindows`);
the editor shows a live warning but lets students pick whatever they want.
Nagging twice in an hour reads as spam and gets notifications turned off.

**Onboarding pre-fills, then fine-tunes.** Step 2 offers rhythm presets
(Early bird / After school / Night owl) that set all three windows in one
tap; step 3 exposes the per-window editor for the students who care. The
permission ask is the final step, after value is explained. Note: for
*existing* users the better ask-moment is after the first lesson completion
(peak reward) — the flow supports both; decide at wiring time.

**Streak freezes: auto-consume, max 2 per gap.** Freezes apply automatically
in `completeLesson` when the gap since the last completion is ≤2 days and
enough freezes are held — no "use freeze?" dialog to miss. Longer absences
still reset the streak (a freeze shouldn't make streaks meaningless). How
freezes are *earned* (weekly gift? coupon-shop item? perfect-lesson reward?)
is an open product question — the demo grants them manually.

**Streak-aware copy.** Notification text bakes in the streak at scheduling
time ("🔥 5-day streak on the line…"; the day's last window gets "Last call —
ends at midnight"). Because text is fixed when scheduled, every `refresh`
re-bakes it — another reason for the rolling schedule.

## What's real vs. stubbed

| Piece | State |
|---|---|
| `ReminderPreferences` (windows, persistence, coalescing) | real |
| `ReminderScheduler` (permission, rolling schedule, skip-if-done, copy) | real, but `refresh` only called from demo surfaces |
| Onboarding flow UI (4 steps, presets, editor, permission) | real UI; app does not gate launch on `onboardingCompleted` |
| Streak freeze consumption in `completeLesson` | real |
| Freeze earning/economy | stubbed (demo grant button) |
| Calendar ❄️ frozen days | real |

## Open questions for review

1. Are 3 windows/day too many as a default? (Duolingo ships 1 + a streak-save
   evening nudge.)
2. Freeze economy: earned by streaks? bought with a future currency? gifted
   weekly?
3. Should onboarding gate first launch for the fall class, or stay optional?
4. Copy tone — how pushy is right for parents watching over shoulders?
