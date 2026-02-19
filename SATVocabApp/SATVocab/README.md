# SAT Vocab – iOS Homepage (SwiftUI)

This folder contains the SwiftUI views and models for the app homepage described in `../PROJECT_OVERVIEW.md`.

## How to run

1. Open **`SATVocabApp.xcodeproj`** (in the repo root) in Xcode.
2. The app target uses a **synchronized root group** on the `SATVocabApp` folder, so all files here are already part of the target:
   - **App entry:** `SATVocabApp.swift` (with `@main`)
   - **ContentView.swift** → shows `HomepageView`
   - **Models/** — UserProgress, LessonGroup, PrizeInfo
   - **Views/HomepageView.swift**, **Views/PrizeDetailSheet.swift**
   - **Views/Components/** — TopBarView, SoftEdgeTabView, LessonCircleView, LessonPathView
3. Select an iOS simulator (e.g. iPhone 16) and press **⌘R** to build and run. Requires **iOS 17+** (for `navigationDestination(item:)` and recent SwiftUI).

## Structure

- **TopBarView** – `# weeks / 25`, `circles_completed × 10 words`, `streak N / 7` (graduation cap, letter, flame).
- **SoftEdgeTabView** – Rounded bar with current topic, week, “next prize”; tappable prize opens **PrizeDetailSheet**.
- **LessonPathView** – Scrollable list of **LessonGroup** rows (each group = 7 circles, same theme/color).
- **LessonCircleView** – One circle per day: completed (green check on top), current (yellow outline), upcoming (gray).
- **PrizeDetailSheet** – Slide-up sheet with QR placeholder, store name, discount, location, expiration.

Navigation from a circle pushes a placeholder **AudioLessonPlaceholderView**; replace it with your real Audio Lesson view when ready.
