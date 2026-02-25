# SAT Vocabulary App — Project Overview

## Target Audience
**All SAT/ACT preparing students**

---

## App Concept
A **Duolingo-style app** focused on SAT vocabulary: students master **1,000 SAT words in 25 weeks** using a structured, peer-reviewed exercise cadence.

---

## Core Value Proposition
**Master 1000 SAT vocabulary in just 25 weeks with peer-reviewed exercises and a clear review cadence.**

---

## Goals
- **Learn the 1,000 SAT vocab words** — full coverage in 25 weeks with a clear review schedule.
- **Keep daily time short** — **~10 min audio lesson** + **~10 min exercises** each day (~20 min total).
- **AUDIO CENTRIC** — Design so kids **want to come back every day**: fun, motivating, and effective vocab lessons built around audio.

---

## Engagement & Rewards
- **7-day streak prize:** Users who maintain a streak from the start of the week through 7 consecutive days receive a **discount coupon at a nearby store**.
- Streaks are counted from the **start of a week**.

---

## Daily User Flow
1. **Listen** to the **audio lesson** for the day.
2. **Complete** the **Daily Problem-Solving Exercises**.
   - Exercises test **new words** and **review older words**.
   - Content is driven by **`vocab_day_assignments.json`**.
   - The app generates **multiple-choice problems** from the assigned words.

---

## App UI: Homepage View (Duolingo-style)

**Reference:** Structure follows the Duolingo-style path (scrollable lesson path, grouped nodes, top metrics).

### Top bar (always visible)
- **Left → right:**  
  **`# weeks / 25 weeks`** (graduation cap icon) | **`circles_completed × 10 words`** (letter icon) | **`streak N / 7`** (flame icon)
- **Metrics calculation:**
  - **# weeks:** Determined by which nth group the user is currently doing (based on internal storage of completed circles/lessons).
  - **circles_completed × 10:** Each circle/lesson = 10 words. Count of completed circles × 10 = total words mastered.
  - **streak N / 7:** Internal storage tracks consecutive days the user completed a lesson/circle.

### Soft-edge tab (below top bar)
- **Rounded edge bar** showing:
  - **Current to-do topic**
  - **nth week**
  - **Next prize** (e.g., "3 days to coupon")
- **Right portion of this bar:** Acts as a sidebar/tappable area for prize info.
- **When tapped:** Opens a **slide-up page** with prize details:
  - QR code
  - Name of the cafe/store
  - Amount of discount
  - Location of cafe/store
  - Expiration date of coupon
  - Image of coupon

### Main content: lesson path
- **Scrollable** vertically; user scrolls to find and tap the desired vocab lesson (day).
- **Groups of circles:**
  - Each group = **7 circles** (5 new vocab days + 2 review days, per `vocab_1000_schedule_25_weeks.xlsx`).
  - Each group has its own **theme**, **name**, **color**, and **image**.
  - **All circles within a group share the same inner circle color.**
  - After one group of 7, the next group of 7 circles gets a **new theme/color**.
- **Each circle = one day:** One circle = one day's lesson (audio + exercises).
  - Each circle loads a **different audio file** and **vocab exercise lesson**.
  - Tapping a circle leads to its respective lesson.

### Circle states
| State | Appearance |
|-------|------------|
| **Completed** | Checkmark **centered inside** the circle (lesson done). |
| **To be completed** | Gray (future / locked or just not done yet). |
| **Current / next lesson not done** | **Yellow/golden outline** on the **single circle** (the next lesson the user hasn't started; not tied to a specific date since users can start any day). |

### Visual separation
- Groups are **clearly separated** visually (different background color per group, card/container, or divider between groups).

### Interaction
- Tapping a circle (especially the one with the yellow/golden outline) opens the **Audio Lesson View** (see below).

### Screen overflow prevention (all iOS devices)
- **Problem:** Each week row shows 7 lesson circles in a horizontal row. With fixed circle size (~52pt) and spacing, the row width (~492pt) exceeded the usable width on many iPhones in portrait (e.g. ~390pt), so content overflowed off the right edge and was cut off.
- **Approach:** Each week’s row of circles is placed inside a **horizontal ScrollView** (scroll indicators off). The row keeps its natural width, but users can swipe horizontally within the row to see all 7 circles. The main screen stays within the device bounds; no horizontal overflow. This works across all iOS device sizes (narrow phones to larger screens) without changing circle size or layout density.

### Themes, review weeks, and hero image (lesson path blocks)

**20 themes (assigned to 20 of 25 weeks):**
- Washington state history 19th century, 20th century, 21st century  
- US history 18th century, 19th century, 20th century, 21st century  
- Technology & AI 1, Technology & AI 2  
- Mental health and Self Improvement 1, Mental health and Self Improvement 2  
- Sports, Climate change sustainability, Pop culture social media trends, Space astronomy, Fitness and nutrition, Sleep, Women in STEM, Women in US history, Philosophy and Ethics  

**Scramble rules:** Themes are scrambled (order randomized) with these constraints:
- **Historical topics** stay in chronological order: Washington 19th → 20th → 21st; US 18th → 19th → 20th → 21st. They do not need to be adjacent, but must not be out of order.
- **“1 & 2” themes** stay sequential: Technology & AI 1 before 2; Mental health 1 before 2. Not required to be adjacent.

**Review weeks (every 5th week):** Weeks **5, 10, 15, 20, 25** are review weeks. They are **not** assigned a theme. Display names:
- Week 5 → **First Review Week**
- Week 10 → **Second Review Week**
- Week 15 → **Third Review Week**
- Week 20 → **Fourth Review Week**
- Week 25 → **Fifth Review Week**

**Hero image placeholder (top of each week card):**
- **Height:** 160 pt (fixed; same for all week cards).
- **Background:** Group theme color for that week.
- **Placeholder content:** SF Symbol (e.g. `photo.fill`) until a real image is added. **Week/theme photos:** Use the **vocabTopics_photos** folder and script (see “Week/Theme Photos” below) to add **black-and-white** images per week; they plug into **Week1Theme** … **Week25Theme** in the asset catalog and show here and in the Audio Lesson cover.
- **Placement:** Inside each lesson-path block, above the “Week N” / theme name and the row of circles. Corners clipped to the card’s rounded rect.

**Soft-edge tab (current topic):** The “current topic” line in the soft-edge tab comes from the **current week’s group**: either the **theme name** (e.g. “Washington state history 19th century”) or the **review week name** (e.g. “First Review Week”). Use the group’s `topicName`; do not derive from progress text like “New words” / “Review”.

**Checkmark (completed lesson):** The completed state shows a **single checkmark centered inside** the circle (no separate badge above the circle). Icon: checkmark, centered in the circle, white on the group’s fill color.

**Week card title:** Each lesson-path card displays **"Week N: &lt;name&gt;"** at the top of the content (below the hero image). For themed weeks, &lt;name&gt; is the theme (e.g. "Washington state history 19th century"). For review weeks, &lt;name&gt; is the review week label: **First Review Week**, **Second Review Week**, **Third Review Week**, **Fourth Review Week**, or **Fifth Review Week** (weeks 5, 10, 15, 20, 25 respectively).

**Day label under each circle:** Below every lesson circle, show **"Day #"** where # is 1–7 within that week. So the first circle in a group is "Day 1", the second "Day 2", … the seventh "Day 7". This is part of the `LessonCircleView` template. Use a small, secondary style (e.g. `.caption`, `.secondary`) so it fits the existing UI.

---

## App UI: Audio Lesson View

**Reference:** Matches the “Now Playing”–style audio lesson screen (dark theme, large art, waveform, playback controls).

**When:** Opened when the user taps today’s lesson circle on the homepage.

### Implemented features (Audio Lesson View)
- **File:** `SATVocab/Views/AudioLessonView.swift` (own file; navigated to from HomepageView).
- **Page background:** `Color(.systemGroupedBackground)` so it matches the homepage and works in light and dark mode.
- **Cover / image block:** Centered, **square** (aspect ratio 1:1), with horizontal spacing on the sides. **Rounded corners** on the `group.themeColor` frame (same style as lesson path). Uses the same theme color and placeholder as that week's LessonPathView. **Dynamic height:** The cover uses remaining vertical space (`.frame(maxHeight: .infinity)`) so it scales to fill the screen; title and content below take their natural height first.
- **25 theme image placeholders:** Asset names **Week1Theme** … **Week25Theme**; when those images are added to the asset catalog they show here (and can be shared with the lesson path). See **Week/Theme photos (vocabTopics_photos)** below for B&W photo workflow. Until then, theme color + SF Symbol `photo.fill` placeholder is shown.
- **Title:** **"Week N: &lt;group name&gt; Day D"** (e.g. "Week 1: Washington state history 19th century Day 1"). **Full line:** No truncation; `.fixedSize(horizontal: false, vertical: true)` so the full title wraps to as many lines as needed.
- **Word buttons:** 2×5 grid from `vocab_day_assignments.json` for the day; **theme-colored** (current word and reached words use `group.themeColor` for background/text). **After first completion:** All 10 buttons stay active (tappable, “reached”) even when the user replays from the start.
- **Waveform:** Progress-based bar (filled by playback); **full width** with side margin; **centered**; current/total time below.
- **Playback:** Play/pause, skip back/forward (15 s); **no auto-restart** when audio ends. **Progress freezes** at end (currentTime = duration); replay from beginning only when user taps play again.
- **Completion state:** When playback reaches the end for the first time: **"To Exercises!"** appears in the top-right (nothing shown before that). Tapping it navigates to **ExerciseView**. All word buttons remain active; `AudioPlaybackController.didReachEnd` and view `hasCompletedPlaybackOnce` drive this.
- **Nav bar:** Back (unchanged). No "Done"; only **"To Exercises!"** after first completion.
- **Audio playback completion (persisted):** “Has the user listened through this lesson’s audio once?” is stored in **UserProgress** as **audioCompletedLessonIds** (a set of lesson indices 0–174). When **audio.didReachEnd** fires, **AudioLessonView** calls **progress.markAudioCompleted(lessonIndex)** and sets **hasCompletedPlaybackOnce = true**. On **onAppear**, if **progress.hasCompletedAudio(lessonIndex)** is true, the view restores **hasCompletedPlaybackOnce** so word buttons and “To Exercises!” are already available when the user returns to that lesson. **Applies to all 175 lessons.** Persistence is via **UserDefaults** (see “Progress persistence” below); the only way to clear it is **Reset Progress** (Me tab) or app deletion.
- **“To Exercises!” button animation:** When the button first appears (playback reaches end), it uses a **jump animation** (scale from 0.6 → 1.15 → 1.0 with spring) and a **theme-colored highlight** (stroke around the button) that fades out after about 1.2 seconds.
- **Light/dark mode:** All fonts and backgrounds use semantic colors (`.primary`, `.secondary`, `Color(.systemGroupedBackground)`) so the screen adapts to appearance.

### Layout (top → bottom)
1. **Top bar**
   - **Back** (chevron left) to return to homepage.
   - **Title:** “Now Playing” (centered).

2. **Lesson visual / album art**
   - Large area; **purple** (or app brand) background.
   - Optional: speaker/lesson image (e.g., host or topic art).

3. **Lesson info**
   - **Lesson title** (e.g., daily vocab lesson title).
   - **Speaker/author** (smaller text, e.g., “SAT Vocab” or narrator name).

4. **Audio progress**
   - **Waveform or progress bar** (e.g., vertical bars).
   - **Played** portion: highlighted (e.g., white).
   - **Unplayed** portion: muted (e.g., gray).
   - **Current time** and **total duration** (e.g., `24:32` / `34:00`).

5. **Playback controls** (centered, bottom)
   - **Previous** (skip back).
   - **Play / Pause** (large circular button, primary).
   - **Next** (skip forward).

6. **After audio completes (first time)**
   - Progress stays at end (no reset to 0:00). **"To Exercises!"** appears in the top-right; tapping it navigates to the **Exercise View** (placeholder; see below). Replaying from the start (tap play again) keeps all word buttons active.

### Navigation
- **Back button** available in both **Audio Lesson View** and **Exercise section** to return to homepage.

---

## App root: tab bar and shared progress

**Reference:** The app root is **ContentView** (`SATVocab/ContentView.swift`), which hosts a **TabView** and a single **UserProgress** instance shared via **.environmentObject(progress)** so all tabs and pushed views (e.g. **AudioLessonView**, **ExerciseView**) use the same progress and persistence.

### Launch screen
- **LaunchScreen.storyboard** (with **UILaunchStoryboardName** in Info.plist): **gradientBackgroundSAT** image centered and **scaleAspectFit** (scaled until restricted by the first limiting dimension). **LaunchScreenBackground** color (white in light mode, black in dark) fills the background. The fanfare asset is **not** used on the launch screen; it is used only for the exercise completion view (see “Completion fanfare” below).

### Tab bar (bottom)
- **Four tabs** with labels and SF Symbol icons:
  - **Home** (`house.fill`) — shows **HomepageView** (lesson path, top bar, soft-edge tab, circles).
  - **Prizes** (`gift.fill`) — shows **PrizesTabView** (see below).
  - **Review** (`book.fill`) — shows **ReviewTabView** (see below).
  - **Me** (`person.circle.fill`) — shows **MeView** (see below).

### Me tab (MeView)
- **Sections** are list headers with **content below** (no navigation to other screens):
  - **Mission** — Short description of the app goal (master 1,000 words in 25 weeks, etc.).
  - **About Us** — Short description of the app and team.
  - **Privacy** — Statement that progress is stored locally and no personal data is collected or shared.
  - **Streak and “days to coupon”:** **UserProgress** tracks **consecutive days** a lesson was completed (**streakCount**, **lastLessonCompletionDate**). **completeLesson()** updates streak (same day = no change; next day = +1; gap = reset to 1). **daysToCoupon** = max(0, 7 − streakCount). Shown in **SoftEdgeTabView** (“X days to coupon”), **TopBarView** (streak N/7), **PrizesTabView** under Next Prize, and **PrizeDetailSheet** (optional **daysToCoupon** under the title).
- **Reset Progress** — Explanation that clearing progress resets completed lessons, streak, and audio state. **Button:** “Reset Progress” (destructive). Tapping it shows an **alert**: “Are you sure?” with message “This will clear all your progress. You cannot undo this.” **Actions:** Cancel | Reset (destructive). Reset calls **progress.resetProgress()**.
  - **Contact Us** — Placeholder contact text (e.g. support email).

### Review tab (ReviewTabView)
- **Dropdown per started week:** For each week where at least one lesson is completed, a **DisclosureGroup** with theme-colored header (“Week N · &lt;group name&gt;”). Tapping expands to show that week’s completed days.
- **Word buttons per day:** For each completed lesson in the week, a section “Day 1” … “Day 7” lists **word buttons** (theme-colored pills) from **VocabAndTimestampsLoader** for that day. Words wrap in a flow layout.
- **Definition sheet on tap:** Tapping a word opens a sheet with **word**, **Definition:**, **Example Sentence:** (from **GlossaryLoader** / **week1_glossary.json**; blank replaced by the word). Example sentence uses the same color as the definition for readability.
- **Empty state:** If no lessons are completed, shows **ContentUnavailableView** (“No lessons yet” / “Complete a lesson on the Home tab to see words here.”).
- **List section spacing:** `.listSectionSpacing(.compact)` for tighter spacing between days.

### Prizes tab (PrizesTabView)
- **Two sections:**
  - **Next Prize** — Single block, **centered at the top**, same data as the homepage prize popup (**progress.nextPrize**). **“X days to coupon”** is shown below the block (from **progress.daysToCoupon**). Block style: image placeholder (e.g. gift icon), store name, discount, expiration. The **Next Prize** content is the **same data object** as the slide-up sheet opened from the Home tab soft-edge bar.
  - **Earned Prizes** — Grid in **two columns**. Each earned prize is a **block** with: image placeholder, **caption area** showing **expiration date**, **date earned**, **business name**, and a tappable line **“For discount, show store this QR code!”**. When that line is tapped, a **popup/overlay** appears with a **placeholder QR code** and a Done button. UI is consistent across blocks. If the user has no earned prizes, show a message (e.g. “No prizes earned yet. Complete a 7-day streak to earn your first prize!”).
- **EarnedPrizeEntry** (in **PrizeInfo.swift**) holds **prize** (PrizeInfo) and **dateEarned** (String). Earned list can be empty until streak logic awards prizes.

### Progress persistence (UserProgress)
- **All of UserProgress** is persisted to **UserDefaults**: **circlesCompleted**, **streakCount**, **audioCompletedLessonIds**, **in-progress exercise state** (current lesson only), and **last audio timestamp** (before first full listen per lesson).
- **When it’s saved:** On **completeLesson()**, **markAudioCompleted(lessonIndex)**, **saveInProgressExercise(...)**, **saveLastAudioTimestamp(...)**, and **resetProgress()**.
- **When it’s loaded:** In **UserProgress**’s **init()** from UserDefaults; exercise and timestamp state loaded on demand.
- **When it’s cleared:** Only when the user taps **Reset Progress** in the Me tab and confirms, or when the app is deleted. **resetProgress()** also clears in-progress exercise and last-audio timestamps.

### Exercise and audio persistence — current lesson only (revisions and intent)

All of the following apply **only to the current lesson** (the next lesson not completed, `lessonIndex == progress.nextLessonIndex`). When the user **redoes** a previous lesson, there is **no** persistence, warning, or auto-navigation for that redo.

| Revision | What was implemented | Intent |
|----------|------------------------|--------|
| **Exercise progress persists when returning to Audio Lesson** | **ExerciseView** restores queue, currentIndex, and correctCount from **UserProgress** on appear when the lesson is the current lesson and saved state exists. Progress is saved after each answer and on disappear. When the user navigates back from ExerciseView to AudioLessonView, exercise state is preserved so tapping "To Exercises!" again resumes where they left off. | Avoid losing exercise progress when the user briefly returns to the audio lesson (e.g. to check a word) without completing the exercises. |
| **"Exercise progress will be lost" warning** | **AudioLessonView** uses a custom back button. When the user taps back to leave the Audio Lesson (go home), if the **current** lesson has **in-progress** exercise state (at least one question answered, not completed), an alert is shown: **"Are you sure? Exercise progress will be lost!"** with **Leave** (clears state and goes home) and **Cancel**. No warning if the user never started exercises. | Confirm before discarding incomplete exercise progress when leaving the lesson. |
| **Auto-navigate on app return (audio or exercises)** | **HomepageView** observes **scenePhase**. When the app enters **background**, the current screen (Audio or Exercise) and lesson index are persisted (**UserProgress** resume context). When the app becomes **active**, that context is applied then cleared. **Current lesson:** If they left from Audio → navigate to that Audio Lesson; if they left from Exercise → navigate to ExerciseView (with persisted progress). **Older lesson:** If they left from Audio → navigate to that Audio Lesson (e.g. audio still playing in background); if they left from Exercise → do not navigate to exercises (show **HomepageView**). Exercise progress and last-audio timestamp are still persisted **only for the current lesson**. Cold open always shows **HomepageView**. | Return users to the screen they were on when they left (audio for any lesson; exercises only for current lesson). Older-lesson exercises do not resume so they land on home. |
| **Audio: pause only when leaving Audio Lesson** | **AudioLessonView** calls **audio.pause()** in **onDisappear** (when navigating to ExerciseView or when tapping back to home). No pause on app background or screen lock. **Background Modes → Audio** is enabled so playback can continue when the app is in the background or the screen is off (podcast-like). | Audio stops when the user explicitly leaves the lesson; it keeps playing when the app is backgrounded or the screen is off. |
| **Last audio timestamp (before first full listen)** | When the user leaves the Audio Lesson (back to home) **before** finishing the first full listen (**hasCompletedPlaybackOnce** is false), the **last word boundary** (timestamp) the playback had passed is saved. When they return to that lesson, playback is **restored to that time and left paused** (no auto-start). After **hasCompletedPlaybackOnce** is true, no timestamp is saved or restored. | Let the user resume from the last word they had reached when they left, instead of starting from the beginning, only until they have completed the audio once. |
| **Now Playing (lock / background)** | When the Audio Lesson view appears, **MPNowPlayingInfoCenter** is updated with the **lesson title** (same as in the view, e.g. "Week 1: Washington state history 19th century Day 1") and **artwork** from the week theme image (**WeekNTheme**) for non–review weeks. Review weeks (e.g. day 6 and 7 have no audio lesson) do not set artwork. | Show the correct lesson title and theme image on the lock screen and in Control Center while audio is playing in the background. |

### Exercise completion animation
- When the user **reaches the exercise completion view** (“You did it!”), the completion view plays a **hop animation**: it appears with a slight scale down and offset, then animates (spring) to full scale and zero offset so the star and text “hop” into place.
- A **completion fanfare** sound (**Fanfare Sound Effects (mp3cut.net).mp3**) is played once when the completion view appears. The file must be in the app bundle; playback is skipped if the resource is missing.

---

## Implementation Decisions (Resolved)

### 1. Yellow/golden outline
- **Answer:** Indicates the **next lesson not done** (not tied to a specific date, since users can start any day).
- **Scope:** Applies to the **single circle** only (not the whole group).
- **Group consistency:** Each group should have the same **inner circle color** for all circles within that group.

### 2. Green check marks (completed lessons)
- **Answer:** Check mark sits **on top of** the circle.

### 3. Soft-edge tab vs. prize info
- **Answer:** "Next prize" is displayed **in the rounded edge bar** (soft-edge tab) below the current topic and nth week.
- **Sidebar:** The right portion of the rounded edge bar acts as the sidebar/tappable area.
- **Prize details:** When tapped, opens a **slide-up page** with:
  - QR code
  - Name of the cafe/store
  - Amount of discount
  - Location of cafe/store
  - Expiration date of coupon
  - Image of coupon

### 4. Group visual delineation
- **Answer:** Groups are **clearly separated** visually (different background color per group, card/container, or divider between groups).
- **Group structure:** Each group = **7 circles** (5 new vocab days + 2 review days, per `vocab_1000_schedule_25_weeks.xlsx`).
- **Group theming:** All circles within a group share the same theme, name, color, and image. After one group of 7, the next group gets a new theme/color.

### 5. Top bar metrics
- **Answer:** Use only these 3 metrics with custom icons (graduation cap | letter | flame).
- **Calculation:**
  - **# weeks:** Based on which nth group the user is currently doing (internal storage of completed circles → deduce group).
  - **circles_completed × 10:** Each circle = 10 words. Count of completed circles × 10 = total words mastered.
  - **streak N / 7:** Internal storage tracks consecutive days the user completed a lesson/circle.

### 6. Audio lesson → exercises
- **Answer:** After audio completes for the first time, show **"To Exercises!"** in the top-right (nothing before that). No auto-navigation; user taps to go to Exercise View. Progress freezes at end; replay from start only on play tap.
- **Navigation:** Back from Audio Lesson and from Exercise View returns to homepage. **ExerciseView** is pushed when user taps **"To Exercises!"** (placeholder screen; real exercises to be wired later).

---

## Clarifying Questions (Before Implementation)

These should be decided before building the homepage and audio views:

1. **Yellow/golden outline**
   - Should the outline indicate the **current day’s lesson** (today’s date) or the **next lesson** the user hasn’t started (could be today or catch-up)?
   - Should the outline apply to the **whole group** (e.g., week container) or only the **single circle** for that day?

2. **Green check marks (completed lessons)**
   - Should the check mark sit **on top of** the circle, **beside** the circle, or **replace the icon inside** the circle once the lesson is done?

3. **Soft-edge tab vs. prize info**
   - Should “next prize” live **inside** the soft-edge tab text (e.g., “3 days to coupon”) only, or also be **duplicated** in the right sidebar?
   - Is the right sidebar **always visible** on the homepage, or only when the user opens a “prize” or “info” panel?

4. **Group visual delineation**
   - Should groups (weeks/units) be **only conceptual** (same background, spacing), or **visually separated** (e.g., different background color per group, card/container, or divider between groups)?

5. **Top bar icons**
   - Should the **graduation cap** and **letter** icons **replace** the Duolingo-style gem and avatar spots, or do you want **all three** metrics (weeks, words, streak) with custom icons as specified (graduation cap | letter | flame)?

6. **Audio lesson → exercises**
   - After the audio ends (or user skips), should the app **auto-navigate** to the daily exercises, or show a **“Continue to exercises”** (or similar) button on the same screen?

---

## Week/Theme Photos (vocabTopics_photos)

- **Folder:** `vocabTopics_photos/` at repo root or `SATVocabApp/vocabTopics_photos/` — place images named by **theme** (or by week as fallback). See table in PHOTOS_README.
- **No B&W:** The script **convert_and_plug_photos.py** **copies** images as-is (no grayscale); originals (e.g. PNG with transparency) are used so theme color shows through.
- **Plug-in:** Output assets are **Week1Theme** … **Week25Theme** in `Assets.xcassets`, used in the lesson path hero and Audio Lesson cover. Weeks 5, 10, 15, 20, 25 are review weeks (no image; app uses theme color + studying placeholder).
- **Run:** From project root: `python3 SATVocabApp/vocabTopics_photos/convert_and_plug_photos.py` (Python 3 only, no Pillow). See `vocabTopics_photos/PHOTOS_README.md` for the full week→theme→filename table.

### Why assignment is by theme (not "received order")

- **Problem:** Assigning week PNGs by **filesystem or received order** (e.g. whatever order files are in the folder, or `Week1.png` → Week 1 without regard to theme) can mismatch the app: the app shows a **fixed theme order** from `LessonGroup.scrambledThemes()` (seed 12345). Week 1 is always "Washington state history 19th century," Week 2 "Washington state history 20th century," etc. If the script had assigned photos in folder order, Week 1 might have shown "Sports" and Week 12 "Washington 19th," which would be wrong.
- **Fix:** The script uses **`WEEK_TO_THEME_FILE`**, which maps **week number → theme-based filename** in the **same order as the app's themes**. Theme-based mapping is applied **first**; only for weeks that still have no file does the script fall back to `WeekN.png` / `01.png` style names.
- **Source of truth:** The app's theme order is defined in `LessonGroup.swift` (scrambled groups: Washington 19th–21st, US 18th–21st, Technology & AI 1–2, Mental health 1–2, then single themes). The Python mapping is kept in sync so each **Week N** asset shows the **correct theme** for that week. The full week→theme→filename table is in **`vocabTopics_photos/PHOTOS_README.md`** and in comments in **`convert_and_plug_photos.py`**.

### Current week→image assignment (modifications and motivation)

The following changes were made to **`WEEK_TO_THEME_FILE`** in **`convert_and_plug_photos.py`** and used to update **`Assets.xcassets`** (Week1Theme … Week24Theme):

| Modification | What was done | Motivation |
|--------------|----------------|------------|
| **Custom week→image mapping** | Week→filename mapping was set to the project’s chosen assignment (see table below). Review weeks 5, 10, 15, 20, 25 remain without an image (theme color + placeholder only). | New images were added in **vocabTopics_photos** and the product owner specified which image should appear for each non-review week. |
| **Dedicated Philosophy & Ethics image** | Week 17 now uses **philosophy_ethics.png** instead of reusing mental_health_1_and_2. | A dedicated image for the Philosophy and Ethics theme was added so that week has its own visual. |
| **Washington 21st century image** | Week 3 uses **washington_state21st.png** (replacing the previous washington_state20th placeholder for 21st century). | Correct filename for the Washington state history 21st century theme. |
| **Reordered images for weeks 7–22** | Weeks 7–9, 11–14, 16–17 now use sports, climate, pop culture, space, fitness, sleep, women in STEM, women in US history, and philosophy_ethics; weeks 18–19 and 21–22 use US history 18th–21st; weeks 23–24 use mental_health_1_and_2. | Aligns the asset catalog with the chosen visual for each week. |

**Current assignment (non-review weeks only):**

| Week | Filename (stem) | Week | Filename (stem) |
|------|-----------------|------|-----------------|
| 1 | chief_seattle_Seattle19th | 14 | women_in_stem |
| 2 | washington_state_history_20th | 16 | women_in_us_history |
| 3 | washington_state21st | 17 | philosophy_ethics |
| 4 | tech_ai_1 | 18 | us_history_18th |
| 6 | tech_ai_2 | 19 | us_history_19th |
| 7 | sports_1 | 21 | us_history_20th |
| 8 | climate_sustainability | 22 | us_history_21st |
| 9 | pop_culture | 23–24 | mental_health_1_and_2 |
| 11 | space_astronomy | 5, 10, 15, 20, 25 | *(review: no image)* |
| 12 | fitness_nutrition | | |
| 13 | sleep | | |

After editing **`WEEK_TO_THEME_FILE`**, run **`python3 SATVocabApp/vocabTopics_photos/convert_and_plug_photos.py`** from the repo root to copy the images into **Assets.xcassets** and update the app.

---

## Exercise View & Templates

- **ExerciseView** (`SATVocab/Views/ExerciseView.swift`): Shown when the user taps **"To Exercises!"** after completing the audio lesson. Loads exercise data from **ExerciseData/** (e.g. `Day1_exercises.json` … `Day7_exercises.json`), shows one question at a time, progress (correct/total) with the **lesson title** (e.g. "Week 1: Washington state history 19th century Day 1") directly below it, and a completion screen with **"Back to home"** that pops to the homepage.
- **One question per word:** Each day has **exactly one question per word** assigned to that day (new + review from the schedule). Day 1 = 10 questions; Day 2–3 = 20; Day 4–5 = 30; Day 6 = 40; Day 7 = 50. Question types alternate between **meaning** (“X most nearly means:”) and **context** (sentence with blank); wrong options in meaning questions use **other words’ definitions** from the same day.
- **Exercise templates (Day 1–7):** In **`exercise_templates/`**:
  - **Day1_exercises_template** … **Day7_exercises_template** — one question per word, answer key at the bottom (e.g. `1. C — mellifluous: sweet-sounding; pleasing to the ear`).
- **Data source:** Word assignments per calendar day from **vocab_schedule_25_weeks.json** (derived from **vocab_1000_schedule_25_weeks.xlsx**); word lists from **vocab_day_assignments.json**. **ExerciseData/** JSON (e.g. `Day1_exercises.json` … `Day7_exercises.json`) is generated by **scripts/generate_week1_exercises.py** using **ExerciseData/week1_glossary.json** (definitions + context sentences for Week 1 words).

### Implemented features (Exercise flow & feedback)

These updates improve clarity, performance, and feel of the exercise experience:

| Feature | What was implemented | Motivation |
|--------|------------------------|------------|
| **Word + definition in feedback** | After each answer (correct or incorrect), the feedback block always shows the **word** (in theme color) and its **definition**. **MultipleChoiceQuestionView** takes an optional `word` and displays it with the definition in a single, consistent block. | Reinforces learning by tying the correct answer to the vocabulary word and its meaning every time, not only when the user is wrong. |
| **Word in ExerciseData JSON** | The **word** for each question is stored in the **ExerciseData** JSON files (e.g. `Day1_exercises.json` … `Day7_exercises.json`) as a `"word"` field. It is extracted from the **Answer Key** section of the corresponding **exercise_templates** file (e.g. `mellifluous` from `B — mellifluous: definition`). | **Reduces overhead per run:** the app only reads the JSON; no need to parse the template or answer key at runtime. Cheaper and simpler for future loads. |
| **Continue resets state** | When the user taps **Continue** after feedback, the view sets **showingFeedback = false** and **selectedIndex = nil**, then calls **onAnswer(isCorrect)**. | Ensures the next question appears in a clean state with no leftover selection or feedback UI. |
| **Fade-in, pulse, and haptic/sound on tap** | On tapping a choice: (1) **Feedback** fades in quickly (opacity transition, ~0.18s). (2) The **tapped choice button** briefly pulses (scale up then back to 1.0). (3) **Correct answer:** medium haptic + success sound (system sound 1057); **wrong answer:** soft haptic only. Sound respects device silent mode. | Differentiates correct (rewarding) vs wrong (softer) feedback; works on device (simulator may not vibrate). |
| **Relisten message in exercises** | Below the question and choices, a theme-colored message: **"Feel free to go back to the audio lesson and relisten unsure words!"** so users know they can revisit the audio without losing exercise progress. | Encourages using the audio to reinforce words they're unsure of. |
| **Completion fanfare** | When the user reaches the **completion view** (“You did it!”), the app plays the **lesson-completion fanfare** once (**Fanfare Sound Effects (mp3cut.net).mp3** from the bundle). Playback uses **AVAudioPlayer** and **.ambient** session so it mixes with the app. | Celebrates finishing a lesson and makes completion feel rewarding. |
| **Back to home pops to root** | The completion screen **"Back to home"** calls **onBackToHome()**, which is passed from **HomepageView** → **AudioLessonView** → **ExerciseView**. In **HomepageView**, **onBackToHome** sets **selectedLesson = nil**, clearing the navigation stack. | Returns the user to **HomepageView** (home) in one tap, instead of only dismissing to **AudioLessonView** and requiring a second back tap. |

### Lesson completion and progress

- **When a lesson is marked complete:** The **circle** is marked complete only when the user **reaches the exercise completion screen** (the “You did it!” view). They do **not** need to tap “Back to home”; **ExerciseView** calls **onLessonComplete()** once when it transitions to the completion state (in **advanceToNext()** when the last question is answered). That triggers **UserProgress.completeLesson()**, which increments **circlesCompleted** so **LessonCircleView** and **LessonPathView** show the checkmark and update the “current” circle.
- **One completion per lesson:** Completion is triggered only from the exercise flow (reaching the completion screen). **onBackToHome** is used only to pop to the homepage; it does not call **completeLesson()**.
- **Linear progression:** The user can redo any **completed** circle (word buttons and “To Exercises!” remain available when they re-enter). They **cannot** jump ahead: circles with **index > nextLessonIndex** are **upcoming** and disabled.
- **Review days (e.g. Day 6–7):** No audio; **ReviewDayView** shows “Continue to exercises” and pushes **ExerciseView**. When the user reaches the exercise completion screen for that review day, **onLessonComplete()** runs and that day is marked complete the same way as audio days.

---

## Vocab Review Schedule (Assignment Rules)

### Source of Truth
The full day-by-day assignment table is in: **`vocab_1000_schedule_25_weeks.xlsx`**.

### Rules Summary

- **10 new words per day** (except on review-only days).
- **Spaced review:** On day **X**, the same words are reviewed again on **day X+1** and **day X+3**.

- **End-of-week review (no new words):**
  - **Day n×7 − 1:** Review only.
    - Reviews words from: **(n×7 − 1) − 1**, **(n×7 − 1) − 3**, **(n×7 − 1) − 4**, **(n×7 − 1) − 5**.
  - **Day n×7:** Review only.
    - Reviews **all** words from days **n×7 − 2, 3, 4, 5, 6**.

- **Review weeks (every 5th week):**
  - Starting on **day n×28 + 1**, the next **5 days** (including that day) are **review-only**.
  - Each of these 5 days reviews **40 words** from the **200 words** learned so far.
  - **Batching:** 4 days’ worth of words per review day (e.g., batch 4 days into one review day).
  - These are marked as **review week** days in the schedule.

- **Total timeline:** **25 weeks** to cover and review all **1,000 words**.

### Excel Schedule (`vocab_1000_schedule_25_weeks.xlsx`)
- **Rows** = days.
- **New word column:** Uses **"Day #"** to indicate which day’s new-word batch is studied.
- **Review column:** Lists the **review word batches** for that day.
- **Review week days** are clearly marked.

---

## Exercise Design

### Data & Template
- **Word assignments:** `vocab_day_assignments.json`
- **Structure and style:** `sample_exercises_template`

### Vocab day assignments JSON format (required for smooth retrieval)
- **Key format:** Use **"Day #"** only (e.g. `"Day 1"`, `"Day 8"`, `"Day 15"`). **Do not** include "Week" in the key names.
- **Day number hops at 6 and 7:** Days **6 and 7** of each week are review-only (no new words), so the day numbers in the keys **skip** those: keys run **1–5**, then **8–12**, then **15–19**, etc. So the sequence is 1, 2, 3, 4, 5, 8, 9, 10, 11, 12, 15, 16, … (no 6, 7, 13, 14, 20, 21, …). There are **125 keys** total (25 weeks × 5 new-word days).
- **Mapping:** For week K (1–25) and day-in-week D (1–5), the key is **"Day \((K-1)×7 + D)\)** (e.g. Week 1 Day 1 → "Day 1", Week 2 Day 1 → "Day 8").
- **Value:** Each key maps to an array of 10 word strings (the new words for that day).
- **Retrieval:** Given (week, dayInWeek) with dayInWeek 1–5, use key `"Day \((week - 1) * 7 + dayInWeek)"`. For dayInWeek 6 or 7, no key exists (review-only).

**Implemented:** `vocab_day_assignments.json` uses **"Day #"** keys only (no "Week" in the name), with day numbers hopping at 6 and 7 (e.g. Day 1–5, Day 8–12, Day 15–19, …). This format is in place for smooth retrieval.

### Template Behavior
The template applies to **all daily sessions** with one important exception:

| Day type | Behavior |
|----------|----------|
| **Regular days** (not n×7 or n×7−1) | **New words** → use **new-word questions**. **Review words** → use **review questions**. |
| **Days n×7 and n×7−1** | **Review-style questions only** (no “new word” question type). |

### Question Types (from template)
- **New words:** Meaning (1–5), Context (6–10).
- **Review:** Meaning, Context, Synonym (e.g., 11–18 Meaning, 19–26 Context, 27–30 Synonym).

### App Implementation
- The exercise **template** is fixed in terms of:
  - Color, size, borders, animations, transitions.
- Only these are **dynamic inputs**:
  - **Correct answer**
  - **Text for options and questions**

So the same template is reused; the app fills in question text, answer choices, and correct answer per day from `vocab_day_assignments.json` and the schedule.

---

## File Reference

| File | Purpose |
|------|--------|
| `vocab_day_assignments.json` | Day-by-day word assignments; source for generating exercises. **Must** use keys **"Day #"** with # hopping at 6 and 7 (1–5, 8–12, 15–19, …)—see “Vocab day assignments JSON format” above. |
| `vocab_1000_schedule_25_weeks.xlsx` | Full 25-week schedule: new-word batches, review batches, review weeks. |
| `sample_exercises_template` | Structure and style for daily vocab exercises (new vs. review, question types). |
| `exercise_templates/Day1_exercises_template` … `Day7_exercises_template` | Filled practice tests for days 1–7 (answer choices + answer key with definitions at bottom). |
| `vocab_schedule_25_weeks.json` | Per-day schedule (new batches + review batches) derived from the 25-week schedule (e.g. `vocab_1000_schedule_25_weeks.xlsx`); used to resolve which words belong to each calendar day. |
| `ExerciseData/week1_glossary.json` | Definitions and context sentences for Week 1 words (Day 1–5 batches); used by the exercise generator. |
| `scripts/generate_week1_exercises.py` | Generates **exercise_templates** and **ExerciseData** for Day 1–7: one question per word, meaning/context mix, wrong options from other words’ definitions. Run from repo root: `python3 SATVocabApp/scripts/generate_week1_exercises.py`. |
| `ExerciseData/Day1_exercises.json` … `Day7_exercises.json` | Per-question exercise data (question, choices, correct index, definition, word) for the app; generated by the script above. |
| `vocabTopics_photos/` | Folder for week/theme photos. Prefer theme-named files (see PHOTOS_README); fallback `Week1.png` … `Week25.png` or `01.png` … `25.png`. |
| `vocabTopics_photos/convert_and_plug_photos.py` | Copies images (no B&W) into `Assets.xcassets` as **Week1Theme** … **Week25Theme**. Assignment by **theme** (WEEK_TO_THEME_FILE) to match app theme order; see PROJECT_OVERVIEW “Week/Theme Photos” and PHOTOS_README. |
| `word_timestamps.json` | Per-day word timestamps for audio highlight and tap-to-seek in Audio Lesson. |
| **App root & tabs** | **ContentView** — TabView (Home, Prizes, Review, Me); **UserProgress** created here and injected via `.environmentObject(progress)`. **MeView** — Me tab (Mission, About Us, Privacy, Reset Progress with confirmation alert, Contact Us). **PrizesTabView** — Next Prize + “X days to coupon” + Earned Prizes grid + QR popup. **ReviewTabView** — Dropdowns per started week, word buttons per day, definition sheet (with example sentence from glossary). **Launch screen** — **LaunchScreen.storyboard** with **gradientBackgroundSAT** (aspect fit), **LaunchScreenBackground** (white/black by appearance). |
| **UserProgress** | Persisted to **UserDefaults** (circlesCompleted, streakCount, lastLessonCompletionDate, audioCompletedLessonIds, in-progress exercise, last audio timestamps, resume context). Cleared only by Reset Progress (Me tab) or app deletion. See “Progress persistence” above. |
| **Fanfare / completion sound** | **Fanfare Sound Effects (mp3cut.net).mp3** in the app bundle is played once when the exercise **completion view** appears (see “Completion fanfare” in Exercise View). |

---

*Last updated: February 2026*
