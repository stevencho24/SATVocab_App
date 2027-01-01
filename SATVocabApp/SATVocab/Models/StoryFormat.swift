//
//  StoryFormat.swift
//  SAT Vocab App
//
//  Story mode (A/B test 1, weeks 18–19): the same 10 words taught with ten short
//  stories or one long story. A lesson offers the choice only when it has long
//  audio in the bundle AND the `story-mode-picker` flag is on for this student.
//
//  Long audio:      LongStories/long_story_Day{N}.mp3
//  Long timestamps: word_timestamps_long.json (same shape as word_timestamps.json)
//

import Foundation

enum StoryFormat: String, CaseIterable, Identifiable {
    case short, long

    var id: String { rawValue }

    var title: String {
        switch self {
        case .short: return "Short stories"
        case .long:  return "One long story"
        }
    }

    var blurb: String {
        switch self {
        case .short: return "A new mini story for every word, like always."
        case .long:  return "One true story from start to finish that uses all 10 words."
        }
    }

    var systemImage: String {
        switch self {
        case .short: return "square.grid.2x2.fill"
        case .long:  return "book.fill"
        }
    }

    // MARK: Availability

    static func longAudioURL(day: Int) -> URL? {
        Bundle.main.url(forResource: "long_story_Day\(day)", withExtension: "mp3")
    }

    /// True when this day can show the picker right now.
    static func isPickerAvailable(day: Int) -> Bool {
        guard longAudioURL(day: day) != nil else { return false }
        #if DEBUG
        // UI tests: `-forceStoryPicker YES` skips waiting for the flag to download.
        if UserDefaults.standard.bool(forKey: "forceStoryPicker") { return true }
        #endif
        return Analytics.isEnabled(.storyModePicker)
    }

    // MARK: The student's choice (kept until they switch)

    private static let choiceKey = "StoryFormat.choice"

    /// Nil until the student has picked once.
    static var savedChoice: StoryFormat? {
        get { UserDefaults.standard.string(forKey: choiceKey).flatMap(StoryFormat.init) }
        set { UserDefaults.standard.set(newValue?.rawValue, forKey: choiceKey) }
    }
}
