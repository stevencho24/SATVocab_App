//
//  VocabAndTimestampsLoader.swift
//  SAT Vocab App
//
//  Loads vocab_day_assignments.json and word_timestamps.json from the bundle.
//  Returns words and (word, timestamp) pairs keyed by "Day #" (1–5, 8–12, …).
//

import Foundation

struct WordWithTimestamp: Identifiable {
    let id: String
    let word: String
    let timestamp: TimeInterval
}

enum VocabAndTimestampsLoader {
    private static var cachedWordToBatchKey: [String: String]? = {
        guard let url = Bundle.main.url(forResource: "vocab_day_assignments", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: [String]] else { return nil }
        var map: [String: String] = [:]
        for (key, words) in json {
            for word in words {
                map[word] = key
            }
        }
        return map
    }()

    /// Batch key ("Day 1", "Day 2", …) that contains the given word. Nil if unknown or file missing.
    static func batchKey(forWord word: String) -> String? {
        cachedWordToBatchKey?[word]
    }

    /// JSON "Day #" key for (groupIndex 0-based, dayInWeek 1–7). Only 1–5 have keys; 6–7 are review.
    static func dayKey(groupIndex: Int, dayInWeek: Int) -> String? {
        guard dayInWeek >= 1, dayInWeek <= 5 else { return nil }
        let n = groupIndex * 7 + dayInWeek
        return "Day \(n)"
    }

    /// Words for the day (from vocab_day_assignments), in order. Returns nil if no key or missing file.
    static func words(forDayKey key: String) -> [String]? {
        guard let url = Bundle.main.url(forResource: "vocab_day_assignments", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: [String]],
              let list = json[key] else { return nil }
        return list
    }

    /// Words for the day from `word_timestamps.json`, ordered by audio timestamp. Preferred for Review tab when it matches the lesson schedule.
    static func wordsFromWordTimestamps(forDayKey key: String) -> [String]? {
        guard let url = Bundle.main.url(forResource: "word_timestamps", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: [String: Double]],
              let dayDict = json[key], !dayDict.isEmpty else { return nil }
        return dayDict.sorted { $0.value < $1.value }.map(\.key)
    }

    /// Word -> timestamp for the day (from word_timestamps). Returns nil if no key or missing file.
    static func timestampsByWord(forDayKey key: String, format: StoryFormat = .short) -> [String: TimeInterval]? {
        let file = format == .long ? "word_timestamps_long" : "word_timestamps"
        guard let url = Bundle.main.url(forResource: file, withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: [String: Double]],
              let dayDict = json[key] else { return nil }
        return dayDict.mapValues { TimeInterval($0) }
    }

    /// Ordered (word, timestamp) for the day. Uses vocab order; timestamp from word_timestamps. Missing timestamp = 0.
    static func wordsWithTimestamps(groupIndex: Int, dayInWeek: Int, format: StoryFormat = .short) -> [WordWithTimestamp] {
        guard let key = dayKey(groupIndex: groupIndex, dayInWeek: dayInWeek),
              let words = words(forDayKey: key),
              let times = timestampsByWord(forDayKey: key, format: format) else { return [] }
        return words.map { word in
            WordWithTimestamp(
                id: word,
                word: word,
                timestamp: times[word] ?? 0
            )
        }
    }
}
