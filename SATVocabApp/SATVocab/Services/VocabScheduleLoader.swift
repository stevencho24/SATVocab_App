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

    /// Review batch keys ("Day 1", "Day 2", …) for the given global day. Nil if schedule missing or day not found.
    static func reviewBatches(forDay globalDay: Int) -> Set<String>? {
        cachedReviewBatchesByDay?[globalDay]
    }
}
