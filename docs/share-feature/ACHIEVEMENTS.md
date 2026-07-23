# Achievements & Shareables — Master Table

What's doable in the app, what data drives it, and the card design for each.
The share/celebration pipeline is generic (`Achievement` model →
`ShareCardView` → `AchievementCelebrationView`), so each row is mostly a
factory method + a trigger call.

## Data the app tracks (as of `feature/share-card`)

| Data | Where | Notes |
|---|---|---|
| `circlesCompleted` | UserDefaults | lessons done (0–175); week = ⌈n/7⌉ |
| `streakCount` | UserDefaults | **capped at 7** (drives the coupon prize UI) |
| `completedDays` | UserDefaults (**new**) | set of start-of-day dates a lesson was completed — powers the calendar + long streaks |
| `longestStreak` | UserDefaults (**new**) | uncapped record, derived from `completedDays` |
| `wordsMastered` | derived | 10 × completed lessons that teach new words |
| `audioCompletedLessonIds` | UserDefaults | per-lesson first full listen |

## Achievement table

| # | Achievement | Trigger | Data needed | Status | Card design |
|---|---|---|---|---|---|
| 1 | **Day complete** | finish a day's exercises | `circlesCompleted` | ✅ built | Week theme photo, "DAY N", week·topic, streak band |
| 2 | **First lesson** | `circlesCompleted == 1` | have | easy | Same as #1 with "DAY 1 ✦ THE JOURNEY BEGINS" energy |
| 3 | **Perfect lesson** | zero wrong answers in a day | needs a mistake counter in `ExerciseView` (correctCount always ends at total) | small add | Theme photo, "100%", "Day N · not a single miss" |
| 4 | **Week complete** | `circlesCompleted % 7 == 0` | have | easy | Theme photo, "WEEK N", topic name |
| 5 | **Review week conquered** | completing week 5/10/15/20/25 | have | easy | Gradient, "REVIEWED & PROVED", weeks covered |
| 6 | **7-day streak → coupon earned** | `streakCount == 7` | have | easy | Flame gradient, "7-DAY STREAK", "coupon unlocked" — ties to the boba/cafe B2B play |
| 7 | **Long streaks (14/30/50/100)** | `longestStreak` crossing milestone | **new tracking (added)** | easy now | Flame gradient, "N-DAY STREAK" |
| 8 | **Words milestones (100/250/500/1000)** | `wordsMastered` crossing | have | easy | Gradient, "250 WORDS", "SAT vocab mastered" |
| 9 | **Halfway there** | `circlesCompleted == 88` | have | easy | Gradient, "HALFWAY", "500 words down" |
| 10 | **Curriculum complete** | `circlesCompleted == 175` | have | easy | Gold gradient, "1,000 WORDS", "25 weeks · done" |
| 11 | **Monthly recap** | month rollover / on demand | `completedDays` (**added**) | built (demo) | **Calendar card**: mini month grid with flame days |
| 12 | **Comeback** | completion after ≥7-day gap | derivable from `completedDays` | later | "BACK AT IT" |
| 13 | **Coupon redeemed** | prize QR shown/redeemed | needs redemption tracking | later (B2B phase) | Store logo + discount |

## Calendar widget (semi-Duolingo)

`StreakCalendarView` — month grid, flame on completed days, ring on today,
month paging. Lives in the **Me tab** (real data from `completedDays`) and in
the demo gallery (sample data). The same grid renders inside the monthly-recap
share card. Note: `completedDays` starts recording from this build — days
completed before this feature shipped won't appear.

## Asset sourcing (offline-friendly — everything ships in the bundle)

Current cards need no external assets: week theme photos (already public-domain
portraits) + procedural artwork (seeded mesh gradients, SF Symbol emblems,
sparkle fields). If we want richer imagery later, best free/legal sources:

| Source | Good for | License |
|---|---|---|
| **Smithsonian Open Access** (si.edu/openaccess) | history/science imagery for week themes | CC0 |
| **Met Open Access** (metmuseum.org) | art/history, high-res | CC0 |
| **Library of Congress** (loc.gov/free-to-use) | US history weeks (already the app's style) | public domain |
| **NASA Image Library** (images.nasa.gov) | Space/Astronomy week (16) | public domain |
| **Wikimedia Commons** | portraits, WA history | check per-file (prefer PD/CC0) |
| **unDraw** (undraw.co) | flat illustrations, tintable to theme colors | open, no attribution |
| **OpenMoji** (openmoji.org) | sticker-style icons for K-pop/photo-booth flair | CC BY-SA 4.0 (attribution) |
| **Kenney** (kenney.nl) | game-style badges/confetti sprites | CC0 |

Avoid Freepik/Flaticon (attribution burden) and Canva exports (license limits
app redistribution). For the real K-pop photocard look, commissioning a student
designer for ~10 frame/sticker PNGs (UGC angle!) would go furthest.

## Demo gallery

Home page "Share demo" pill → gallery sheet listing every card above with
sample data; tap any row for the full-screen celebration. Launch args:
`-shareCardDemo` opens the gallery, `-demoAchievement <index>` jumps straight
to a card. All DEMO-ONLY — remove before release.
