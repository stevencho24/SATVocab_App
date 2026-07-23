//
//  Achievement.swift
//  SAT Vocab App
//
//  A shareable accomplishment shown in the full-screen celebration and
//  rendered onto the share photocard. General frame: lesson completions,
//  streak milestones, and future achievements (week complete, coupon earned…)
//  all fit the same headline/subtitle/streak shape.
//

import SwiftUI

struct Achievement {
    /// Big headline on the card, e.g. "DAY 12" or "7-DAY STREAK".
    let headline: String
    /// One-line context under the headline, e.g. "Week 2 · US History 19th Century".
    let subtitle: String
    /// Current streak in days — the card's only stat.
    let streakCount: Int
    let themeColor: Color
    /// Asset-catalog photo (Week{N}Theme); nil → theme-color gradient.
    let imageName: String?

    // MARK: - Factories

    static func lessonComplete(group: LessonGroup, dayNumber: Int, streakCount: Int) -> Achievement {
        Achievement(
            headline: "DAY \(dayNumber)",
            subtitle: "Week \(group.id + 1) · \(group.name)",
            streakCount: streakCount,
            themeColor: group.themeColor,
            imageName: group.isReviewWeek ? nil : "Week\(group.id + 1)Theme"
        )
    }

    static func streakMilestone(days: Int, themeColor: Color = .orange) -> Achievement {
        Achievement(
            headline: "\(days)-DAY STREAK",
            subtitle: "Showed up every single day",
            streakCount: days,
            themeColor: themeColor,
            imageName: nil
        )
    }
}
