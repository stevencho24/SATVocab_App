//
//  LessonGroup.swift
//  SAT Vocab App
//
//  Each group = 7 circles (5 new vocab days + 2 review days). Same theme, name, color, image.
//  Weeks 5, 10, 15, 20, 25 are Review Weeks. 20 content themes assigned in fixed block order.
//
//  Block 1 – US History (Weeks 1-4)
//  Block 2 – Women & Washington History (Weeks 6-9)
//  Block 3 – Tech & STEM (Weeks 11-14)
//  Block 4 – Environment & Culture (Weeks 16-19)
//  Block 5 – Health & Wellness (Weeks 21-24)
//

import SwiftUI

struct LessonGroup: Identifiable {
    let id: Int
    /// Display name: theme topic or review-week label.
    let name: String
    /// Same as name; used for soft-edge tab (current topic).
    let topicName: String
    let themeColor: Color
    /// SF Symbol shown next to the week title row.
    let imageName: String
    /// True for weeks 5, 10, 15, 20, 25.
    let isReviewWeek: Bool
    /// 7 lessons (days) in this group.
    let lessonIds: [Int]

    // MARK: - Fixed theme assignment (index 0 = Week 1, skip review weeks 5/10/15/20/25)

    /// Ordered content themes for the 20 instructional weeks, in curriculum order.
    private static let contentThemes: [(name: String, icon: String)] = [
        // Block 1: US History (Weeks 1–4)
        ("US History 18th Century",              "scroll.fill"),
        ("US History 19th Century",              "scroll.fill"),
        ("US History 20th Century",              "doc.text.fill"),
        ("US History 21st Century",              "flag.fill"),
        // Block 2: Women & Washington History (Weeks 6–9)
        ("Women in US History",                  "person.fill"),
        ("Washington History 19th Century",      "leaf.fill"),
        ("Washington History 20th Century",      "leaf.fill"),
        ("Washington History 21st Century",      "leaf.fill"),
        // Block 3: Tech & STEM (Weeks 11–14)
        ("Tech 1 (1980–2000s)",                  "cpu.fill"),
        ("Tech 2 (2000–Present)",                "laptopcomputer"),
        ("Women in STEM",                        "atom"),
        ("Sports",                               "sportscourt.fill"),
        // Block 4: Environment & Culture (Weeks 16–19)
        ("Climate Change Sustainability",        "leaf.arrow.circlepath"),
        ("Pop Culture",                          "music.note"),
        ("Space Astronomy",                      "moon.stars.fill"),
        ("Philosophy and Ethics",                "brain.head.profile"),
        // Block 5: Health & Wellness (Weeks 21–24)
        ("Fitness and Nutrition",                "figure.run"),
        ("Sleep",                                "moon.zzz.fill"),
        ("Mental Health and Self Improvement 1", "heart.fill"),
        ("Mental Health and Self Improvement 2", "heart.text.square.fill"),
    ]

    private static let reviewWeekLabels = [
        "Review: Weeks 1–4",
        "Review: Weeks 6–9",
        "Review: Weeks 11–14",
        "Review: Weeks 16–19",
        "Review: Weeks 21–24",
    ]

    // MARK: - Factory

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
            .orange.opacity(0.7), .purple.opacity(0.7), .pink.opacity(0.7),
        ]

        // Track how many content weeks and review weeks we've seen so far.
        var contentIndex = 0
        var reviewIndex = 0

        return (0..<groupCount).map { groupIndex in
            let start = groupIndex * circlesPerGroup
            let end   = min(start + circlesPerGroup, totalLessons)
            let weekNumber = groupIndex + 1
            let isReview = (weekNumber % 5 == 0)

            let name: String
            let icon: String

            if isReview {
                name = reviewIndex < reviewWeekLabels.count ? reviewWeekLabels[reviewIndex] : "Review Week"
                icon = "book.fill"
                reviewIndex += 1
            } else {
                let entry = contentIndex < contentThemes.count
                    ? contentThemes[contentIndex]
                    : (name: "Week \(weekNumber)", icon: "book.fill")
                name = entry.name
                icon = entry.icon
                contentIndex += 1
            }

            return LessonGroup(
                id: groupIndex,
                name: name,
                topicName: name,
                themeColor: themeColors[groupIndex % themeColors.count],
                imageName: icon,
                isReviewWeek: isReview,
                lessonIds: Array(start..<end)
            )
        }
    }
}
