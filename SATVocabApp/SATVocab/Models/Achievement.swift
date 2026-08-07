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
    /// First-person message sent alongside the card image (iMessage previews
    /// crop the card, so the text carries the brag on its own). Picked from a
    /// per-type pool, Duolingo-flex tone; seeded so the same card always
    /// shares the same line.
    let shareText: String

    /// Deterministic pool pick (String.hashValue is per-process randomized,
    /// so seeds are plain ints like the day or streak count).
    private static func pick(_ pool: [String], seed: Int) -> String {
        pool[abs(seed) % pool.count]
    }

    // MARK: - Factories (one per achievement type — see docs/achievements.md)

    static func lessonComplete(group: LessonGroup, dayNumber: Int, streakCount: Int) -> Achievement {
        Achievement(
            headline: "DAY \(dayNumber)",
            subtitle: "Week \(group.id + 1) · \(group.name)",
            streakCount: streakCount,
            themeColor: group.themeColor,
            artwork: group.isReviewWeek ? .emblem(systemName: "book.fill") : .photo(assetName: "Week\(group.id + 1)Theme"),
            shareText: pick([
                "I just learned 10 more SAT words! Day \(dayNumber) done.",
                "Day \(dayNumber) done. My vocabulary is getting dangerous.",
                "10 new SAT words just moved into my brain. Day \(dayNumber) complete.",
                "Locked in and finished Day \(dayNumber). 10 more words down.",
                "Academic weapon behavior: Day \(dayNumber) done, 10 new words.",
                "Another day, another 10 SAT words. Day \(dayNumber) in the books.",
            ], seed: dayNumber)
        )
    }

    static func perfectLesson(group: LessonGroup, dayNumber: Int, streakCount: Int) -> Achievement {
        Achievement(
            headline: "100%",
            subtitle: "Day \(dayNumber) · not a single miss",
            streakCount: streakCount,
            themeColor: group.themeColor,
            artwork: group.isReviewWeek ? .emblem(systemName: "book.fill") : .photo(assetName: "Week\(group.id + 1)Theme"),
            shareText: pick([
                "Perfect lesson today, 10 for 10 on my SAT words!",
                "10 for 10 on Day \(dayNumber). Not a single miss.",
                "100% today. The SAT should be worried.",
                "Flawless run on Day \(dayNumber). Every word right.",
                "Zero misses today. Certified academic weapon.",
            ], seed: dayNumber)
        )
    }

    static func weekComplete(group: LessonGroup, streakCount: Int) -> Achievement {
        Achievement(
            headline: "WEEK \(group.id + 1)",
            subtitle: group.isReviewWeek ? "\(group.name): reviewed & proved" : "\(group.name): complete",
            streakCount: streakCount,
            themeColor: group.themeColor,
            artwork: group.isReviewWeek ? .emblem(systemName: "book.fill") : .photo(assetName: "Week\(group.id + 1)Theme"),
            shareText: group.isReviewWeek
                ? pick([
                    "Review week done, I proved I still know my SAT words!",
                    "Tested on everything, forgot nothing. Review week done.",
                    "Review week cleared. The words are staying put.",
                ], seed: group.id)
                : pick([
                    "Week \(group.id + 1) done, 50 more SAT words learned!",
                    "A whole week of vocab conquered. 50 new words!",
                    "Week \(group.id + 1) cleared. My vocabulary grew by 50 words.",
                    "50 words this week. The SAT is running out of surprises.",
                ], seed: group.id)
        )
    }

    static func streakMilestone(days: Int) -> Achievement {
        // streakCount 0: the headline IS the streak — the band shows the brand instead.
        Achievement(
            headline: "\(days)-DAY STREAK",
            subtitle: "Showed up every single day",
            streakCount: 0,
            themeColor: WeekTheme.amber.base,
            artwork: .emblem(systemName: "flame.fill"),
            shareText: pick([
                "\(days) days of SAT vocab in a row!",
                "\(days)-day streak and counting. Try me.",
                "Haven't missed a day in \(days) days. Locked in.",
                "\(days) straight days. This streak has a mind of its own.",
                "Day \(days) of showing up. The streak lives.",
            ], seed: days)
        )
    }

    /// 7-day streak prize — the coupon unlock (boba/cafe partnerships later).
    static func couponEarned(streakCount: Int) -> Achievement {
        Achievement(
            headline: "COUPON UNLOCKED",
            subtitle: "7 straight days: treat earned",
            streakCount: streakCount,
            themeColor: AppColor.prize,
            artwork: .emblem(systemName: "gift.fill"),
            shareText: pick([
                "7 days straight of SAT vocab. I earned myself a treat!",
                "One week streak = one free treat. Studying pays.",
                "7-day streak complete. Time to cash in my coupon.",
                "Studied 7 days in a row and all I got was an actual coupon.",
            ], seed: streakCount)
        )
    }

    static func wordsMilestone(words: Int, streakCount: Int) -> Achievement {
        Achievement(
            headline: "\(words) WORDS",
            subtitle: "SAT vocabulary mastered",
            streakCount: streakCount,
            themeColor: Palette.purple500,
            artwork: .emblem(systemName: "text.book.closed.fill"),
            shareText: pick([
                "I've mastered \(words) SAT words!",
                "\(words) SAT words live in my head now. Rent free.",
                "\(words) words down. Dictionary status loading.",
                "My vocab count just hit \(words). Casual.",
            ], seed: words)
        )
    }

    static func curriculumComplete(streakCount: Int) -> Achievement {
        Achievement(
            headline: "1,000 WORDS",
            subtitle: "25 weeks · the whole curriculum",
            streakCount: streakCount,
            themeColor: WeekTheme.blue.deep,
            artwork: .emblem(systemName: "graduationcap.fill"),
            shareText: pick([
                "I finished all 1,000 SAT words. 25 weeks, done!",
                "1,000 SAT words. Every single one. Done.",
                "25 weeks, 1,000 words, zero shortcuts. Finished.",
            ], seed: streakCount)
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
            artwork: .calendar(completedDays: completedDays, month: month),
            shareText: pick([
                "\(dayCount) days of SAT vocab in \(month.formatted(.dateTime.month(.wide)))!",
                "\(month.formatted(.dateTime.month(.wide))) recap: \(dayCount) days on the grind.",
                "Showed up \(dayCount) days in \(month.formatted(.dateTime.month(.wide))). Built different.",
            ], seed: dayCount)
        )
    }
}
