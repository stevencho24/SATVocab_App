//
//  UserProgress.swift
//  SAT Vocab App
//
//  Tracks completed circles, streak, and "audio completed once" per lesson.
//  Persists to UserDefaults; reset only via Reset Progress or app deletion.
//

import Foundation

private let kCirclesCompleted = "UserProgress.circlesCompleted"
private let kStreakCount = "UserProgress.streakCount"
private let kAudioCompletedIds = "UserProgress.audioCompletedLessonIds"

/// Tracks user progress for top bar, lesson completion, and audio playback state.
final class UserProgress: ObservableObject {
    /// Number of lesson circles completed (each circle = 10 words).
    @Published var circlesCompleted: Int

    /// Consecutive days the user completed a lesson (0–7 for current week).
    @Published var streakCount: Int

    /// Lesson indices (0–174) for which the user has listened through the audio once.
    @Published var audioCompletedLessonIds: Set<Int>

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

    /// Words mastered = circles completed × 10.
    var wordsMastered: Int {
        circlesCompleted * 10
    }

    /// Index of the next lesson not done (0-based). This circle gets the yellow/golden outline.
    var nextLessonIndex: Int {
        circlesCompleted
    }

    init() {
        self.circlesCompleted = UserDefaults.standard.object(forKey: kCirclesCompleted) as? Int ?? 0
        self.streakCount = UserDefaults.standard.object(forKey: kStreakCount) as? Int ?? 0
        let ids = UserDefaults.standard.array(forKey: kAudioCompletedIds) as? [Int] ?? []
        self.audioCompletedLessonIds = Set(ids)
    }

    func completeLesson() {
        circlesCompleted += 1
        save()
    }

    /// Call when the user has listened through this lesson's audio once.
    func markAudioCompleted(lessonIndex: Int) {
        audioCompletedLessonIds.insert(lessonIndex)
        save()
    }

    func hasCompletedAudio(lessonIndex: Int) -> Bool {
        audioCompletedLessonIds.contains(lessonIndex)
    }

    /// Clears all progress (circles, streak, audio-completed set). Call after user confirms.
    func resetProgress() {
        circlesCompleted = 0
        streakCount = 0
        audioCompletedLessonIds = []
        save()
    }

    private func save() {
        UserDefaults.standard.set(circlesCompleted, forKey: kCirclesCompleted)
        UserDefaults.standard.set(streakCount, forKey: kStreakCount)
        UserDefaults.standard.set(Array(audioCompletedLessonIds).sorted(), forKey: kAudioCompletedIds)
    }
}
