//
//  ExerciseQuestion.swift
//  SAT Vocab App
//
//  Model for a single multiple-choice question. Loaded from DayN_exercises.json.
//

import Foundation

struct ExerciseQuestion: Codable, Identifiable {
    let question: String
    let choices: [String]
    let correctIndex: Int
    let definition: String
    /// Vocab word for this question (from answer key); shown with definition in feedback.
    let word: String?

    var id: String { question + choices.joined() }

    /// Returns a copy with choices shuffled and correctIndex updated.
    func shuffled() -> ExerciseQuestion {
        var indices = Array(0..<choices.count)
        indices.shuffle()
        let newChoices = indices.map { choices[$0] }
        let newCorrectIndex = indices.firstIndex(of: correctIndex) ?? 0
        return ExerciseQuestion(
            question: question,
            choices: newChoices,
            correctIndex: newCorrectIndex,
            definition: definition,
            word: word
        )
    }
}

struct ExerciseSet: Codable {
    let day: Int
    let questions: [ExerciseQuestion]
}
