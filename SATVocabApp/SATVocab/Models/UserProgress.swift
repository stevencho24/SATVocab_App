//
//  UserProgress.swift
//  SAT Vocab App
//
//  Tracks completed circles, streak, and "audio completed once" per lesson.
//  Also: in-progress exercise state (current lesson only) and last audio timestamp (before first full listen).
//  Persists to UserDefaults; reset only via Reset Progress or app deletion.
//

import Foundation

private let kCirclesCompleted = "UserProgress.circlesCompleted"
private let kStreakCount = "UserProgress.streakCount"
private let kLastLessonCompletionDate = "UserProgress.lastLessonCompletionDate"
private let kAudioCompletedIds = "UserProgress.audioCompletedLessonIds"
private let kInProgressExercise = "UserProgress.inProgressExercise"
private let kLastAudioTimestamps = "UserProgress.lastAudioTimestamps"
private let kResumeLessonIndex = "UserProgress.resumeLessonIndex"
private let kResumeScreen = "UserProgress.resumeScreen"
private let kCompletedDays = "UserProgress.completedDays"
private let kLongestStreak = "UserProgress.longestStreak"
private let kStreakFreezes = "UserProgress.streakFreezes"
private let kFrozenDays = "UserProgress.frozenDays"
private let kConsecutiveDays = "UserProgress.currentStreak"
private let kFreezeWeeksGranted = "UserProgress.freezeWeeksGranted"

/// Screen user was on when app went to background; used to resume on .active.
enum ResumeScreen: String, Codable {
    case audio
    case exercise
}

/// Persisted in-progress exercise state (current lesson only). Used to restore when returning to exercises or when app becomes active.
struct InProgressExerciseState: Codable {
    let lessonIndex: Int
    let currentIndex: Int
    let correctCount: Int
    let totalQuestions: Int
    let queue: [ExerciseQuestion]
}

/// Tracks user progress for top bar, lesson completion, and audio playback state.
final class UserProgress: ObservableObject {
    /// Number of lesson circles completed (each circle = 10 words).
    @Published var circlesCompleted: Int

    /// Consecutive days the user completed a lesson (0–7); resets if a day is missed.
    @Published var streakCount: Int

    /// Session-only debug flag. When true, all lesson circles are tappable and tapping
    /// a circle marks all days up to it as complete. Resets to false when the app is killed.
    @Published var debugModeEnabled: Bool = false

    /// Last calendar day (start of day) when a lesson was completed; used for consecutive-day streak.
    private var lastLessonCompletionDate: Date?

    /// Days left to earn the 7-day coupon (0 = ready to claim).
    var daysToCoupon: Int { max(0, 7 - streakCount) }

    /// True once the user has completed at least one lesson today. When false, the
    /// top-bar streak shows a red warning dot (today's task isn't done yet).
    var completedToday: Bool {
        completedDays.contains(Calendar.current.startOfDay(for: Date()))
    }

    /// Lesson indices (0–174) for which the user has listened through the audio once.
    @Published var audioCompletedLessonIds: Set<Int>

    /// Start-of-day dates on which at least one lesson was completed.
    /// Powers the streak calendar and long-streak achievements. Recording began
    /// with the share feature — earlier completions are not backfilled.
    @Published var completedDays: Set<Date>

    /// Longest run of consecutive completion days ever (uncapped, unlike streakCount).
    @Published var longestStreak: Int

    /// Streak freezes held. Earned automatically (see freeze economy below) and
    /// consumed automatically in completeLesson to cover missed days.
    @Published var streakFreezes: Int

    /// Missed days that a freeze covered (shown as ❄️ on the calendar).
    @Published var frozenDays: Set<Date>

    // MARK: - Freeze economy (Steven's PR#1 feedback)
    // Start with 0 freezes; earn +2 on the first 7-day streak, then +1 for every
    // additional week the run survives (weeks 1–2 are peak streak-death per Duolingo).
    // `streakCount` caps at 7 for the weekly-coupon display, so it can't tell week 2
    // from week 1 — we track an uncapped, freeze-aware run counter for grants.

    /// Uncapped consecutive-day streak (freeze-aware) — the "fire" streak shown in
    /// the top bar. Unlike `streakCount` (capped at 7 for the weekly coupon), this
    /// keeps counting: 12, 30, 100…
    @Published private(set) var currentStreak: Int
    /// Highest week milestone (run / 7) we've already granted freezes for; reset when the run breaks.
    private var freezeWeeksGranted: Int
    /// Freezes granted for a run reaching `week` weeks: 2 for the first week, 1 thereafter.
    private func freezeGrant(forWeek week: Int) -> Int { week == 1 ? 2 : 1 }

    /// Next prize (shared with homepage popup and Prizes tab).
    var nextPrize: PrizeInfo { PrizeInfo.sample }

    /// Total groups = 25; current group is derived from circlesCompleted.
    static let totalWeeks = 25
    static let circlesPerGroup = 7

    /// 1-based week (group) the user is currently in.
    var currentWeek: Int {
        guard circlesCompleted > 0 else { return 1 }
        return min(((circlesCompleted - 1) / Self.circlesPerGroup) + 1, Self.totalWeeks)
    }

    /// Words mastered: 10 per completed lesson that has new words (audio lesson). Review-only days (e.g. 6–7, review weeks) do not add to the count.
    var wordsMastered: Int {
        (0..<circlesCompleted).reduce(0) { sum, idx in
            let globalDay = idx + 1
            return sum + (VocabScheduleLoader.hasNewWords(forDay: globalDay) ? 10 : 0)
        }
    }

    /// Index of the next lesson not done (0-based). This circle gets the yellow/golden outline.
    var nextLessonIndex: Int {
        circlesCompleted
    }

    init() {
        self.circlesCompleted = UserDefaults.standard.object(forKey: kCirclesCompleted) as? Int ?? 0
        self.streakCount = UserDefaults.standard.object(forKey: kStreakCount) as? Int ?? 0
        if let ti = UserDefaults.standard.object(forKey: kLastLessonCompletionDate) as? TimeInterval {
            self.lastLessonCompletionDate = Date(timeIntervalSinceReferenceDate: ti)
        } else {
            self.lastLessonCompletionDate = nil
        }
        let ids = UserDefaults.standard.array(forKey: kAudioCompletedIds) as? [Int] ?? []
        self.audioCompletedLessonIds = Set(ids)
        let dayIntervals = UserDefaults.standard.array(forKey: kCompletedDays) as? [TimeInterval] ?? []
        self.completedDays = Set(dayIntervals.map { Date(timeIntervalSinceReferenceDate: $0) })
        self.longestStreak = UserDefaults.standard.object(forKey: kLongestStreak) as? Int ?? 0
        self.streakFreezes = UserDefaults.standard.object(forKey: kStreakFreezes) as? Int ?? 0
        let frozenIntervals = UserDefaults.standard.array(forKey: kFrozenDays) as? [TimeInterval] ?? []
        self.frozenDays = Set(frozenIntervals.map { Date(timeIntervalSinceReferenceDate: $0) })
        // Freeze-economy counters. Backfill an unset run from the (capped) streak so
        // existing progress isn't penalized; grants haven't been given retroactively.
        self.currentStreak = UserDefaults.standard.object(forKey: kConsecutiveDays) as? Int
            ?? (UserDefaults.standard.object(forKey: kStreakCount) as? Int ?? 0)
        self.freezeWeeksGranted = UserDefaults.standard.object(forKey: kFreezeWeeksGranted) as? Int ?? 0
    }

    /// Debug only: instantly mark all days up to and including `index` as complete.
    /// Does not modify streak or last-completion date.
    func jumpToDay(_ index: Int) {
        circlesCompleted = index + 1
        save()
    }

    func completeLesson() {
        circlesCompleted += 1
        let cal = Calendar.current
        let today = cal.startOfDay(for: Date())
        if let last = lastLessonCompletionDate {
            if cal.isDate(last, inSameDayAs: today) {
                // Same day: don't increment streak
            } else if let yesterday = cal.date(byAdding: .day, value: -1, to: today), cal.isDate(last, inSameDayAs: yesterday) {
                streakCount = min(7, streakCount + 1)
                currentStreak += 1
            } else if coverGapWithFreezes(from: last, to: today, calendar: cal) {
                // Missed day(s) fully covered by streak freezes: streak survives.
                streakCount = min(7, streakCount + 1)
                currentStreak += 1
            } else {
                // Run broke: reset, and re-arm the first-week (+2) bonus for next time.
                streakCount = 1
                currentStreak = 1
                freezeWeeksGranted = 0
            }
        } else {
            streakCount = 1
            currentStreak = 1
            freezeWeeksGranted = 0
        }
        lastLessonCompletionDate = today
        completedDays.insert(today)
        longestStreak = max(longestStreak, currentRunLength(endingOn: today, calendar: cal))
        grantStreakFreezesIfEarned()
        save()
    }

    /// Freeze economy: grant freezes for any newly-reached week milestone in the
    /// current run — +2 for the first week, +1 for each subsequent week.
    private func grantStreakFreezesIfEarned() {
        let weeksReached = currentStreak / 7
        guard weeksReached > freezeWeeksGranted else { return }
        for week in (freezeWeeksGranted + 1)...weeksReached {
            streakFreezes += freezeGrant(forWeek: week)
        }
        freezeWeeksGranted = weeksReached
    }

    /// If every missed day strictly between `last` and `today` can be covered
    /// by held freezes, consume them, mark the days frozen, and return true.
    /// SKELETON: covers up to 2 missed days per gap (Duolingo-style cap) so a
    /// long absence still resets the streak.
    private func coverGapWithFreezes(from last: Date, to today: Date, calendar cal: Calendar) -> Bool {
        let gapDays = (cal.dateComponents([.day], from: last, to: today).day ?? 0) - 1
        guard gapDays > 0, gapDays <= 2, gapDays <= streakFreezes else { return false }
        for offset in 1...gapDays {
            if let missed = cal.date(byAdding: .day, value: offset, to: last) {
                frozenDays.insert(missed)
            }
        }
        streakFreezes -= gapDays
        return true
    }

    /// Consecutive completion days ending on `day` (inclusive), from completedDays.
    private func currentRunLength(endingOn day: Date, calendar cal: Calendar) -> Int {
        var run = 0
        var cursor = day
        while completedDays.contains(cursor) {
            run += 1
            guard let previous = cal.date(byAdding: .day, value: -1, to: cursor) else { break }
            cursor = previous
        }
        return run
    }

    /// Call when the user has listened through this lesson's audio once.
    func markAudioCompleted(lessonIndex: Int) {
        audioCompletedLessonIds.insert(lessonIndex)
        save()
    }

    func hasCompletedAudio(lessonIndex: Int) -> Bool {
        audioCompletedLessonIds.contains(lessonIndex)
    }

    // MARK: - In-progress exercise (current lesson only)

    /// Save in-progress exercise state. Call only when lessonIndex == nextLessonIndex.
    func saveInProgressExercise(lessonIndex: Int, currentIndex: Int, correctCount: Int, totalQuestions: Int, queue: [ExerciseQuestion]) {
        let state = InProgressExerciseState(lessonIndex: lessonIndex, currentIndex: currentIndex, correctCount: correctCount, totalQuestions: totalQuestions, queue: queue)
        guard let data = try? JSONEncoder().encode(state) else { return }
        UserDefaults.standard.set(data, forKey: kInProgressExercise)
    }

    /// Load in-progress exercise state if it exists and matches the given lesson.
    func loadInProgressExercise(lessonIndex: Int) -> InProgressExerciseState? {
        guard let data = UserDefaults.standard.data(forKey: kInProgressExercise),
              let state = try? JSONDecoder().decode(InProgressExerciseState.self, from: data),
              state.lessonIndex == lessonIndex else { return nil }
        return state
    }

    /// Clear in-progress exercise state (e.g. when user completes exercises or confirms leaving).
    func clearInProgressExercise() {
        UserDefaults.standard.removeObject(forKey: kInProgressExercise)
    }

    /// True if there is saved in-progress exercise state for the current lesson (nextLessonIndex).
    var hasInProgressExerciseForCurrentLesson: Bool {
        loadInProgressExercise(lessonIndex: nextLessonIndex) != nil
    }

    // MARK: - Resume context (for auto-navigate on app return)

    /// In-memory: lesson and screen the user is currently on. Set by AudioLessonView/ExerciseView onAppear, cleared onDisappear.
    private var currentLessonContext: (lessonIndex: Int, screen: ResumeScreen)?

    /// Call from AudioLessonView/ExerciseView onAppear.
    func setCurrentLessonContext(lessonIndex: Int, screen: ResumeScreen) {
        currentLessonContext = (lessonIndex, screen)
    }

    /// Call from AudioLessonView/ExerciseView onDisappear.
    func clearCurrentLessonContext() {
        currentLessonContext = nil
    }

    /// Call when app enters background: persist current context so we can resume on .active.
    func saveResumeContextFromCurrentContext() {
        guard let (idx, screen) = currentLessonContext else { return }
        UserDefaults.standard.set(idx, forKey: kResumeLessonIndex)
        UserDefaults.standard.set(screen.rawValue, forKey: kResumeScreen)
    }

    /// Load saved resume context (nil if none or after clear). Call when app becomes active.
    func loadResumeContext() -> (lessonIndex: Int, screen: ResumeScreen)? {
        guard let raw = UserDefaults.standard.string(forKey: kResumeScreen),
              let screen = ResumeScreen(rawValue: raw),
              UserDefaults.standard.object(forKey: kResumeLessonIndex) != nil else { return nil }
        let idx = UserDefaults.standard.integer(forKey: kResumeLessonIndex)
        return (idx, screen)
    }

    /// Clear persisted resume context after applying on .active.
    func clearResumeContext() {
        UserDefaults.standard.removeObject(forKey: kResumeLessonIndex)
        UserDefaults.standard.removeObject(forKey: kResumeScreen)
    }

    // MARK: - Last audio timestamp (before first full listen only)

    /// Save last playback position (word boundary) for a lesson. Call only when hasCompletedPlaybackOnce is false.
    /// Each story format keeps its own position, because the two recordings don't line up.
    func saveLastAudioTimestamp(lessonIndex: Int, format: StoryFormat = .short, time: TimeInterval) {
        var dict = (UserDefaults.standard.dictionary(forKey: kLastAudioTimestamps) as? [String: Double]) ?? [:]
        dict[audioPositionKey(lessonIndex, format)] = time
        UserDefaults.standard.set(dict, forKey: kLastAudioTimestamps)
    }

    /// Load saved timestamp for lesson. Nil if never saved or already completed first listen.
    func loadLastAudioTimestamp(lessonIndex: Int, format: StoryFormat = .short) -> TimeInterval? {
        guard let dict = UserDefaults.standard.dictionary(forKey: kLastAudioTimestamps) as? [String: Double],
              let t = dict[audioPositionKey(lessonIndex, format)] else { return nil }
        return t
    }

    /// Short keeps the original key, so positions saved by older builds still load.
    private func audioPositionKey(_ lessonIndex: Int, _ format: StoryFormat) -> String {
        format == .short ? "\(lessonIndex)" : "\(lessonIndex)-\(format.rawValue)"
    }

    /// Clears all progress (circles, streak, audio-completed set, in-progress exercise, last audio timestamps, resume context). Call after user confirms.
    func resetProgress() {
        circlesCompleted = 0
        streakCount = 0
        lastLessonCompletionDate = nil
        audioCompletedLessonIds = []
        completedDays = []
        longestStreak = 0
        streakFreezes = 0
        frozenDays = []
        currentStreak = 0
        freezeWeeksGranted = 0
        clearInProgressExercise()
        clearResumeContext()
        UserDefaults.standard.removeObject(forKey: kLastAudioTimestamps)
        UserDefaults.standard.removeObject(forKey: kLastLessonCompletionDate)
        save()
    }

    private func save() {
        UserDefaults.standard.set(circlesCompleted, forKey: kCirclesCompleted)
        UserDefaults.standard.set(streakCount, forKey: kStreakCount)
        if let d = lastLessonCompletionDate {
            UserDefaults.standard.set(d.timeIntervalSinceReferenceDate, forKey: kLastLessonCompletionDate)
        } else {
            UserDefaults.standard.removeObject(forKey: kLastLessonCompletionDate)
        }
        UserDefaults.standard.set(Array(audioCompletedLessonIds).sorted(), forKey: kAudioCompletedIds)
        UserDefaults.standard.set(completedDays.map { $0.timeIntervalSinceReferenceDate }.sorted(), forKey: kCompletedDays)
        UserDefaults.standard.set(longestStreak, forKey: kLongestStreak)
        UserDefaults.standard.set(streakFreezes, forKey: kStreakFreezes)
        UserDefaults.standard.set(frozenDays.map { $0.timeIntervalSinceReferenceDate }.sorted(), forKey: kFrozenDays)
        UserDefaults.standard.set(currentStreak, forKey: kConsecutiveDays)
        UserDefaults.standard.set(freezeWeeksGranted, forKey: kFreezeWeeksGranted)
    }
}
