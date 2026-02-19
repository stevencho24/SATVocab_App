//
//  UserProgress.swift
//  SAT Vocab App
//
//  Tracks completed circles (→ # weeks, words = circles × 10), and streak (consecutive days).
//

import Foundation

/// Tracks user progress for top bar: weeks, words mastered, streak.
final class UserProgress: ObservableObject {
    /// Number of lesson circles completed (each circle = 10 words).
    @Published var circlesCompleted: Int = 0
    
    /// Consecutive days the user completed a lesson (0–7 for current week).
    @Published var streakCount: Int = 0
    
    /// Total groups = 25; current group is derived from circlesCompleted (7 circles per group).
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
    
    func completeLesson() {
        circlesCompleted += 1
        // In a real app, also update streak (e.g. if completed today, increment streak).
    }
}
