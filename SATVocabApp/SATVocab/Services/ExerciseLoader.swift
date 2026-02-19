//
//  ExerciseLoader.swift
//  SAT Vocab App
//
//  Loads exercise JSON for Week 1 only (Day 1–7). Other weeks return nil.
//

import Foundation

enum ExerciseLoader {
    /// Load exercise set for the given day-in-week (1–7). Only week 1 (groupIndex == 0) has data.
    static func load(groupIndex: Int, dayInWeek: Int) -> ExerciseSet? {
        guard groupIndex == 0, dayInWeek >= 1, dayInWeek <= 7 else { return nil }
        let name = "Day\(dayInWeek)_exercises"
        guard let url = Bundle.main.url(forResource: name, withExtension: "json", subdirectory: "ExerciseData")
            ?? Bundle.main.url(forResource: name, withExtension: "json") else {
            return nil
        }
        do {
            let data = try Data(contentsOf: url)
            return try JSONDecoder().decode(ExerciseSet.self, from: data)
        } catch {
            return nil
        }
    }
}
