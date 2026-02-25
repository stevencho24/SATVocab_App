//
//  GlossaryLoader.swift
//  SAT Vocab App
//
//  Loads glossary JSON (e.g. week1_glossary.json) for word -> definition lookup in Review tab.
//

import Foundation

enum GlossaryLoader {
    private static var cachedDefinitions: [String: String]? = {
        guard let url = Bundle.main.url(forResource: "week1_glossary", withExtension: "json", subdirectory: "ExerciseData")
            ?? Bundle.main.url(forResource: "week1_glossary", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let definitions = json["definitions"] as? [String: String] else { return nil }
        return definitions
    }()

    private static var cachedContextSentences: [String: String]? = {
        guard let url = Bundle.main.url(forResource: "week1_glossary", withExtension: "json", subdirectory: "ExerciseData")
            ?? Bundle.main.url(forResource: "week1_glossary", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let sentences = json["contextSentences"] as? [String: String] else { return nil }
        return sentences
    }()

    /// Returns definition for the word if found in loaded glossary; nil otherwise.
    static func definition(for word: String) -> String? {
        cachedDefinitions?[word]
    }

    /// Returns context sentence for the word with _____ replaced by the word. Nil if not in glossary.
    static func contextSentence(for word: String) -> String? {
        guard let raw = cachedContextSentences?[word] else { return nil }
        return raw.replacingOccurrences(of: "_____", with: word)
    }
}
