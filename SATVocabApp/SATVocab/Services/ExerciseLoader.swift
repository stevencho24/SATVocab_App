//
//  ExerciseLoader.swift
//  SAT Vocab App
//
//  Loads exercise JSON from `ExerciseData/Day{N}_exercises.json` where N is the global calendar day (1–175).
//

import Foundation

enum ExerciseLoader {
    /// `groupIndex` is the 0-based week row (`LessonGroup.id`). `dayInWeek` is 1–7 within that week.
    /// Bundle file name: `Day(globalDay)_exercises.json` with `globalDay = groupIndex * 7 + dayInWeek`.
    static func load(groupIndex: Int, dayInWeek: Int) -> ExerciseSet? {
        guard dayInWeek >= 1, dayInWeek <= UserProgress.circlesPerGroup else { return nil }
        let globalDay = groupIndex * UserProgress.circlesPerGroup + dayInWeek
        guard globalDay >= 1, globalDay <= UserProgress.totalWeeks * UserProgress.circlesPerGroup else { return nil }
        let name = "Day\(globalDay)_exercises"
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
