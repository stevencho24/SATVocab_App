//
//  SATVocabAppTests.swift
//  SATVocabAppTests
//
//  Created by Steven Cho on 2/18/26.
//

import AVFoundation
import Foundation
import Testing
@testable import SATVocabApp

/// The long-story lessons are plain files, so a missing or mismatched one would only
/// show up when a student opens that day. Check all ten here instead.
struct LongStoryContentTests {

    static let days = [120, 121, 122, 123, 124, 127, 128, 129, 130, 131]

    @Test(arguments: days)
    func lessonIsComplete(day: Int) throws {
        let url = try #require(StoryFormat.longAudioURL(day: day), "no audio for Day \(day)")
        let duration = try AVAudioPlayer(contentsOf: url).duration
        #expect((8 * 60...16 * 60).contains(Int(duration)), "Day \(day) is \(Int(duration)) s")

        let words = try #require(VocabAndTimestampsLoader.words(forDayKey: "Day \(day)"))
        let times = try #require(VocabAndTimestampsLoader.timestampsByWord(forDayKey: "Day \(day)", format: .long))
        #expect(Set(times.keys) == Set(words))

        // In lesson order, each word starts well after the one before, and the last one has room to play.
        let ordered = words.compactMap { times[$0] }
        #expect(ordered.count == 10)
        #expect(zip(ordered, ordered.dropFirst()).allSatisfy { $1 - $0 > 20 })
        #expect(ordered[9] < duration - 30)
    }

    @Test func otherDaysHaveNoLongStory() {
        for day in 1...175 where !Self.days.contains(day) {
            #expect(StoryFormat.longAudioURL(day: day) == nil)
        }
    }

    @Test func eachFormatKeepsItsOwnPosition() {
        let progress = UserProgress()
        progress.saveLastAudioTimestamp(lessonIndex: 9_999, format: .short, time: 12)
        progress.saveLastAudioTimestamp(lessonIndex: 9_999, format: .long, time: 34)
        #expect(progress.loadLastAudioTimestamp(lessonIndex: 9_999) == 12)
        #expect(progress.loadLastAudioTimestamp(lessonIndex: 9_999, format: .long) == 34)
    }
}
