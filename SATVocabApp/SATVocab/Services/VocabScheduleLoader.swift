//
//  VocabScheduleLoader.swift
//  SAT Vocab App
//
//  Loads vocab_schedule_25_weeks.json. Exposes reviewBatches for a given global day (1–175).
//

import Foundation

private struct ScheduleDay: Codable {
    let day: Int
    let newBatches: [String]
    let reviewBatches: [String]
    let reviewWeek: Bool
}

private struct ScheduleFile: Codable {
    let days: [ScheduleDay]
}

enum VocabScheduleLoader {
    private static var cachedReviewBatchesByDay: [Int: Set<String>]? = {
        guard let url = Bundle.main.url(forResource: "vocab_schedule_25_weeks", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let file = try? JSONDecoder().decode(ScheduleFile.self, from: data) else { return nil }
        var map: [Int: Set<String>] = [:]
        for d in file.days {
            map[d.day] = Set(d.reviewBatches)
        }
        return map
    }()

    /// Set of global days (1–175) that have new words (audio lesson). Used for words-mastered count.
    private static var cachedDaysWithNewWords: Set<Int>? = {
        guard let url = Bundle.main.url(forResource: "vocab_schedule_25_weeks", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let file = try? JSONDecoder().decode(ScheduleFile.self, from: data) else { return nil }
        return Set(file.days.filter { !$0.newBatches.isEmpty }.map(\.day))
    }()

    /// Review batch keys ("Day 1", "Day 2", …) for the given global day. Nil if schedule missing or day not found.
    static func reviewBatches(forDay globalDay: Int) -> Set<String>? {
        cachedReviewBatchesByDay?[globalDay]
    }

    /// True if this global day (1–175) has new words taught (i.e. has an audio lesson). Days 6–7 and review-week days return false.
    static func hasNewWords(forDay globalDay: Int) -> Bool {
        cachedDaysWithNewWords?.contains(globalDay) ?? false
    }
}
