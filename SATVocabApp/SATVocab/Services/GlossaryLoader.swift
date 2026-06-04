//
//  GlossaryLoader.swift
//  SAT Vocab App
//
//  Loads all bundled `weekN_glossary.json` files under ExerciseData and merges them
//  for word → definition / example sentence lookup (Review tab, etc.).
//

import Foundation

enum GlossaryLoader {
    private static let merged: (definitions: [String: String], contextRaw: [String: String]) = buildMerged()

    /// Returns definition for the word if found in any loaded glossary; nil otherwise.
    static func definition(for word: String) -> String? {
        merged.definitions[word]
    }

    /// Returns one example sentence for the word with _____ replaced by the word. Nil if not in glossary.
    static func contextSentence(for word: String) -> String? {
        guard let raw = merged.contextRaw[word] else { return nil }
        return raw.replacingOccurrences(of: "_____", with: word)
    }

    // MARK: - Merge all week glossaries

    private static func buildMerged() -> (definitions: [String: String], contextRaw: [String: String]) {
        var definitions: [String: String] = [:]
        var contextRaw: [String: String] = [:]

        for url in glossaryJSONURLs() {
            guard let data = try? Data(contentsOf: url),
                  let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let defs = json["definitions"] as? [String: String] else { continue }

            for (w, d) in defs {
                definitions[w] = d
            }

            if let ctx = json["contextSentences"] as? [String: Any] {
                for (word, value) in ctx {
                    if let sentence = firstContextSentence(from: value) {
                        contextRaw[word] = sentence
                    }
                }
            }
        }

        return (definitions, contextRaw)
    }

    /// All `weekN_glossary.json` (N = 1…25), numeric order. Tries `ExerciseData/` then bundle root so resources are found regardless of copy layout.
    private static func glossaryJSONURLs() -> [URL] {
        let subdir = "ExerciseData"
        var result: [URL] = []
        for n in 1...25 {
            let base = "week\(n)_glossary"
            if let u = Bundle.main.url(forResource: base, withExtension: "json", subdirectory: subdir)
                ?? Bundle.main.url(forResource: base, withExtension: "json") {
                result.append(u)
            }
        }
        return result
    }

    /// Picks one template sentence: nested `{"1":...,"6":...}`, or a plain string.
    private static func firstContextSentence(from value: Any) -> String? {
        if let s = value as? String { return s }
        guard let dict = value as? [String: Any] else { return nil }
        if let s = dict["1"] as? String { return s }
        let keys = dict.keys.compactMap { Int($0) }.sorted()
        for k in keys {
            if let s = dict[String(k)] as? String { return s }
        }
        return dict.values.compactMap { $0 as? String }.first
    }
}
