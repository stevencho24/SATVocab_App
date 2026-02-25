//
//  LessonGroup.swift
//  SAT Vocab App
//
//  Each group = 7 circles (5 new vocab days + 2 review days). Same theme, name, color, image.
//  Weeks 5, 10, 15, 20, 25 are Review Weeks. 20 themes assigned to the other 20 weeks (scrambled, with ordering constraints).
//

import SwiftUI

struct LessonGroup: Identifiable {
    let id: Int
    /// Display name: theme topic or "First Review Week", "Second Review Week", etc.
    let name: String
    /// Same as name; used for soft-edge tab (current topic).
    let topicName: String
    let themeColor: Color
    let imageName: String
    /// True for weeks 5, 10, 15, 20, 25.
    let isReviewWeek: Bool
    /// 7 lessons (days) in this group.
    let lessonIds: [Int]

    // MARK: - Theme list and scramble (ordering constraints preserved)

    /// Single themes (no ordering constraint with others).
    private static let singleThemes: [String] = [
        "Sports", "Climate change sustainability", "Pop culture social media trends", "Space astronomy",
        "Fitness and nutrition", "Sleep", "Women in STEM", "Women in US history", "Philosophy and Ethics"
    ]

    /// Scrambled theme order: shuffle groups then flatten. Historical and "1 & 2" groups stay in order (see PROJECT_OVERVIEW).
    private static func scrambledThemes() -> [String] {
        let tech = ["Technology & AI 1", "Technology & AI 2"]
        let mental = ["Mental health and Self Improvement 1", "Mental health and Self Improvement 2"]
        let wash = ["Washington state history 19th century", "Washington state history 20th century", "Washington state history 21st century"]
        let us = ["US history 18th century", "US history 19th century", "US history 20th century", "US history 21st century"]
        var orderedGroups: [[String]] = [wash, us, tech, mental, singleThemes]
        var rng = SeededRandomNumberGenerator(seed: 12345)
        orderedGroups.shuffle(using: &rng)
        return orderedGroups.flatMap { $0 }
    }

    static func allGroups(totalLessons: Int = 175) -> [LessonGroup] {
        let circlesPerGroup = 7
        let groupCount = (totalLessons + circlesPerGroup - 1) / circlesPerGroup
        let themeColors: [Color] = [
            .green, .blue, .orange, .purple, .pink,
            .mint, .teal, .indigo, .cyan, .brown,
            .green.opacity(0.8), .blue.opacity(0.8), .orange.opacity(0.8),
            .purple.opacity(0.8), .pink.opacity(0.8), .mint.opacity(0.8),
            .teal.opacity(0.8), .indigo.opacity(0.8), .cyan.opacity(0.8),
            .brown.opacity(0.8), .green.opacity(0.7), .blue.opacity(0.7),
            .orange.opacity(0.7), .purple.opacity(0.7), .pink.opacity(0.7)
        ]
        let imageNames = (0..<groupCount).map { _ in "book.fill" }
        let themes = Self.scrambledThemes()
        let reviewWeekNames = ["First Review Weeks 1-4", "Second Review Weeks 6-9", "Third Review Weeks 11-14", "Fourth Review Weeks 16-19", "Fifth Review Weeks 21-24"]

        return (0..<groupCount).map { groupIndex in
            let start = groupIndex * circlesPerGroup
            let end = min(start + circlesPerGroup, totalLessons)
            let weekNumber = groupIndex + 1
            let isReview = (weekNumber % 5 == 0)
            let name: String
            let topicName: String
            if isReview {
                let reviewIndex = weekNumber / 5 - 1
                name = reviewIndex < reviewWeekNames.count ? reviewWeekNames[reviewIndex] : "Review Week"
                topicName = name
            } else {
                let themeIndex = themeIndexForWeek(weekNumber)
                name = themeIndex < themes.count ? themes[themeIndex] : "Week \(weekNumber)"
                topicName = name
            }
            return LessonGroup(
                id: groupIndex,
                name: name,
                topicName: topicName,
                themeColor: themeColors[groupIndex % themeColors.count],
                imageName: imageNames[groupIndex],
                isReviewWeek: isReview,
                lessonIds: Array(start..<end)
            )
        }
    }

    /// Maps week number (1-based) to index into scrambled theme array. Weeks 5,10,15,20,25 are review (no theme).
    private static func themeIndexForWeek(_ weekNumber: Int) -> Int {
        let reviewWeeksBefore = weekNumber / 5
        return weekNumber - 1 - reviewWeeksBefore
    }
}

/// Deterministic RNG for reproducible theme order.
struct SeededRandomNumberGenerator: RandomNumberGenerator {
    private var state: UInt64
    init(seed: UInt64) { state = seed }
    mutating func next() -> UInt64 {
        state = state &* 6364136223846793005 &+ 1442695040888963407
        return state
    }
}
