# Revisions

Documented changes and their motivation.

---

## Review weeks, fanfare, and review UI (recent)

### 1. Fanfare volume and preparation

- **Where:** `SATVocab/Views/ExerciseView.swift` — `playCompletionFanfare()`
- **Change:** Set completion fanfare volume to **0.5** and call **`prepareToPlay()`** before `play()`.
- **Motivation:** Lower volume avoids the fanfare being too loud; `prepareToPlay()` reduces playback delay when the completion view appears.

### 2. Review weeks: 7 circles, 200 words (30+30+30+30+30+30+20)

- **Where:** `vocab_schedule_25_weeks.json`, `SATVocab/Views/Components/LessonPathView.swift`
- **Change:** Review weeks (weeks 5, 10, 15, 20, 25) now have **7 visible and interactive** circles (one per day). Words reviewed total **200 per review week**: **30 words** on each of days 1–6 and **20 words** on day 7. All words come from prior weeks (after the previous review week); `newBatches` stay empty. Review-week days do not add to “words mastered” (no new words).
- **Schedule:** Each review week’s 20 batch slots (previously 4 batches × 5 days) are redistributed as **3+3+3+3+3+3+2** across the 7 days. Days that were previously empty (e.g. 34–35, 62–63) now have `reviewBatches` and `reviewWeek: true`.
- **UI:** All 7 circles are shown and tappable for review weeks (no 5-circle limit). No audio; purely review exercises. Pencil icon and “review day” behavior unchanged for these days.
- **Motivation:** Consistent 7-day layout for every week; 200 words reviewed per review week with a clear 30/30/30/30/30/30/20 split.

### 3. Review question header: “Reviewing Week X, Day Y”

- **Where:** `SATVocab/Views/ExerciseView.swift` — review banner text
- **Change:** Replaced the fixed text **“Reviewing Previous Words!”** with text that states **which week and day** the current question’s word comes from (e.g. “Reviewing Week 2, Day 3”).
- **Implementation:** Added `reviewHeaderText(for:)`: uses the question’s word → `VocabAndTimestampsLoader.batchKey(forWord:)` (e.g. `"Day 12"`) → parse day number → `week = (globalDay - 1) / 7 + 1`, `dayInWeek = (globalDay - 1) % 7 + 1`. Fallback: “Reviewing previous words.” if the batch key is missing or unparseable.
- **Motivation:** Users see exactly which lesson day is being reviewed instead of a generic message.

### 4. Pencil icon for purely review days

- **Where:** `SATVocab/Views/Components/LessonCircleView.swift` and `LessonPathView.swift`
- **Change:** For lesson circles that are **purely review** (day 6 or 7 in any week, or any day in a review week), show a **pencil** SF Symbol instead of headphones. Checkmark still used for completed.
- **Implementation:** Added `isReviewDay: Bool` to `LessonCircleView`. In `LessonGroupRow`, `isReviewDay = group.isReviewWeek || dayInWeek == 6 || dayInWeek == 7`. Icon logic: if `isReviewDay` and not completed → `"pencil"`; else unchanged (checkmark / headphones).
- **Motivation:** Visually distinguishes “review / exercises only” days from “audio lesson + exercises” days.
