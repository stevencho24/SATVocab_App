//
//  Achievement.swift
//  SAT Vocab App
//
//  A shareable accomplishment shown in the full-screen celebration and
//  rendered onto the share photocard. General frame: lesson completions,
//  streak milestones, words milestones, monthly recaps, and future
//  achievements all fit the same headline/subtitle/streak/artwork shape.
//  Full catalog + triggers: docs/achievements.md in the workspace.
//

import SwiftUI

struct Achievement {
    /// What fills the card's photo area.
    enum Artwork {
        /// Asset-catalog photo; nil → seeded mesh gradient, no motif.
        case photo(assetName: String?)
        /// Mesh gradient + big sticker-style SF Symbol motif + sparkles.
        case emblem(systemName: String)
        /// Mini streak calendar panel over the mesh (monthly recap).
        case calendar(completedDays: Set<Date>, month: Date)
    }

    /// Big headline on the card, e.g. "DAY 12" or "30-DAY STREAK".
    let headline: String
    /// One-line context under the headline, e.g. "Week 2 · US History 19th Century".
    let subtitle: String
    /// Current streak in days — the card's only stat (0 hides the streak band).
    let streakCount: Int
    let themeColor: Color
    let artwork: Artwork

    // MARK: - Factories (one per achievement type — see docs/achievements.md)

    static func lessonComplete(group: LessonGroup, dayNumber: Int, streakCount: Int) -> Achievement {
        Achievement(
            headline: "DAY \(dayNumber)",
            subtitle: "Week \(group.id + 1) · \(group.name)",
            streakCount: streakCount,
            themeColor: group.themeColor,
            artwork: group.isReviewWeek ? .emblem(systemName: "book.fill") : .photo(assetName: "Week\(group.id + 1)Theme")
        )
    }

    static func perfectLesson(group: LessonGroup, dayNumber: Int, streakCount: Int) -> Achievement {
        Achievement(
            headline: "100%",
            subtitle: "Day \(dayNumber) · not a single miss",
            streakCount: streakCount,
            themeColor: group.themeColor,
            artwork: group.isReviewWeek ? .emblem(systemName: "book.fill") : .photo(assetName: "Week\(group.id + 1)Theme")
        )
    }

    static func weekComplete(group: LessonGroup, streakCount: Int) -> Achievement {
        Achievement(
            headline: "WEEK \(group.id + 1)",
            subtitle: group.isReviewWeek ? "\(group.name) — reviewed & proved" : "\(group.name) — complete",
            streakCount: streakCount,
            themeColor: group.themeColor,
            artwork: group.isReviewWeek ? .emblem(systemName: "book.fill") : .photo(assetName: "Week\(group.id + 1)Theme")
        )
    }

    static func streakMilestone(days: Int) -> Achievement {
        // streakCount 0: the headline IS the streak — the band shows the brand instead.
        Achievement(
            headline: "\(days)-DAY STREAK",
            subtitle: "Showed up every single day",
            streakCount: 0,
            themeColor: WeekTheme.amber.base,
            artwork: .emblem(systemName: "flame.fill")
        )
    }

    /// 7-day streak prize — the coupon unlock (boba/cafe partnerships later).
    static func couponEarned(streakCount: Int) -> Achievement {
        Achievement(
            headline: "COUPON UNLOCKED",
            subtitle: "7 straight days — treat earned",
            streakCount: streakCount,
            themeColor: AppColor.prize,
            artwork: .emblem(systemName: "gift.fill")
        )
    }

    static func wordsMilestone(words: Int, streakCount: Int) -> Achievement {
        Achievement(
            headline: "\(words) WORDS",
            subtitle: "SAT vocabulary mastered",
            streakCount: streakCount,
            themeColor: Palette.purple500,
            artwork: .emblem(systemName: "text.book.closed.fill")
        )
    }

    static func curriculumComplete(streakCount: Int) -> Achievement {
        Achievement(
            headline: "1,000 WORDS",
            subtitle: "25 weeks · the whole curriculum",
            streakCount: streakCount,
            themeColor: WeekTheme.blue.deep,
            artwork: .emblem(systemName: "graduationcap.fill")
        )
    }

    static func monthlyRecap(completedDays: Set<Date>, month: Date, streakCount: Int) -> Achievement {
        let dayCount = completedDays.filter {
            Calendar.current.isDate($0, equalTo: month, toGranularity: .month)
        }.count
        return Achievement(
            headline: "\(dayCount) DAYS",
            subtitle: month.formatted(.dateTime.month(.wide)) + " on the grind",
            streakCount: streakCount,
            themeColor: WeekTheme.teal.base,
            artwork: .calendar(completedDays: completedDays, month: month)
        )
    }
}
