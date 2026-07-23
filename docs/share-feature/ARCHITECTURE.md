# Architecture & Reasoning

The system is three layers — data, card, presentation — plus one service.
Every piece is offline-only by design (the app has no backend; see
PROJECT_OVERVIEW.md).

## Components

| File | Role |
|---|---|
| `Models/Achievement.swift` | The general frame: `headline` / `subtitle` / `streakCount` / `themeColor` / `artwork`. One static factory per achievement type. |
| `Models/UserProgress.swift` | Added `completedDays: Set<Date>` (per-day completion history) and `longestStreak: Int` (uncapped). Persisted in UserDefaults like everything else. |
| `Views/Components/ShareCardView.swift` | The photocard. Fixed 360×560pt design, rendered at 3x → 1080×1680 PNG via `ImageRenderer` (`isOpaque = false` — transparent corners, see § Rendering). |
| `Views/Components/AchievementCelebrationView.swift` | Full-screen celebration: gradient + Canvas confetti + spring-in card + share actions. Presented with `fullScreenCover`. |
| `Views/Components/StreakCalendarView.swift` | Duolingo-style month grid (flame = completed day, ring = today, chevron paging). `compact:` mode renders inside the monthly-recap card. |
| `Views/Components/AchievementDemoGallery.swift` | DEMO ONLY. Sample data for all 11 cards. |
| `Services/InstagramStoryShare.swift` | Direct story share via pasteboard URL scheme. Dormant until a Meta app ID is set. |

## Flow

```
ExerciseView (last question answered)
  → progress.completeLesson()          // streak, completedDays, longestStreak
  → completionView "Share your win"
  → fullScreenCover(AchievementCelebrationView(.lessonComplete(...)))
      → ShareCardView.renderImage(achievement:)   // on-device PNG
      → ShareLink(ShareCardImage)                 // system share sheet
      → [InstagramStoryShare.shareSticker]        // if Meta app ID set
```

Adding a new achievement = one factory in `Achievement` + one trigger call
that presents `AchievementCelebrationView`. Nothing else changes.

## Key decisions and why

**Why a generic `Achievement` model instead of per-feature views?**
Emre + Steven want streak shares, week shares, milestone shares later. One
frame (headline/subtitle/streak/artwork) means new shareables are data, not
UI work. The demo gallery proves 11 types render from the same pipeline.

**Why render the card to a PNG instead of sharing a live view?**
(a) `ShareLink` needs a `Transferable` payload — PNG travels everywhere
(iMessage, IG, Save to Photos). (b) What the user previews is byte-identical
to what gets shared. (c) The Instagram pasteboard API needs image data anyway.

**Rendering gotcha we hit (don't regress this):** the card PNG must be
rendered with `isOpaque = false` and the card's own rounded-rect clip as the
outermost shape. Early version rendered a square PNG and re-clipped it in the
celebration view with a *different* corner radius — during the spring/tilt
animation the square corners and a double border peeked out.

**Why UserDefaults, not Core Data/files?**
Matches every other piece of state in the app (`UserProgress` precedent).
The new `completedDays` set is ≤175 dates — trivial. Note: history only
records from this build forward; `streakCount` stays capped at 7 because the
coupon-prize UI depends on that cap — `longestStreak` is the uncapped one.

**Why procedural artwork (MeshGradient + SF Symbol emblems) for non-photo
cards?** No licensing risk, nothing to download (offline constraint, and the
app is already ~2.8 GB with audio), and theme-color-driven so every week
family looks coherent. A seeded PRNG warps the mesh per headline so card
types don't look copy-pasted. Sparkle/dot-texture overlays were tried and
removed after review — keep it clean. If we want real imagery later there's
a vetted CC0 source list in the workspace docs (ask Emre).

**Why confetti on Canvas?** 70 pieces as one Canvas draw in a
`TimelineView(.animation)` — no per-piece view diffing, no dropped frames on
older devices.

## Instagram Story (Spotify/Strava-style)

`instagram-stories://share?source_application=<META_APP_ID>` + a pasteboard
payload (`com.instagram.sharedSticker.stickerImage` + background gradient
colors). No SDK, no network from our side. Since 2022 Instagram requires a
registered Meta app ID (free — developers.facebook.com); until
`InstagramStoryShare.metaAppID` is filled in, `isAvailable` is false and the
button hides. `Info.plist` already declares `LSApplicationQueriesSchemes:
instagram-stories`. Test on a real device — the simulator has no Instagram.

## Before release checklist

- [ ] Remove `AchievementDemoGallery`, the home-page pill, and the launch-arg
      hooks (all marked `DEMO ONLY`)
- [ ] Register Meta app ID → fill `InstagramStoryShare.metaAppID`
- [ ] Wire remaining achievement triggers (see ACHIEVEMENTS.md)
- [ ] Add mistake counter to `ExerciseView` for the perfect-lesson card
