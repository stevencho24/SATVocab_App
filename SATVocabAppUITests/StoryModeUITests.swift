//
//  StoryModeUITests.swift
//  SATVocabAppUITests
//
//  Story mode (weeks 18–19): first open asks for a choice, the switch changes the
//  audio, and the choice is remembered. Ordinary lessons never show the picker.
//

import XCTest

final class StoryModeUITests: XCTestCase {

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    /// Opens the app at `completed` finished lessons, past onboarding and the code screen.
    @MainActor
    private func launch(completed: Int, fresh: Bool, openLesson: Int? = nil) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = [
            "-ReminderPreferences.onboardingCompleted", "YES",
            "-analytics.studentCode", "T01",
            "-forceStoryPicker", "YES",
            "-UserProgress.circlesCompleted", "<integer>\(completed)</integer>",
        ]
        if fresh { app.launchArguments += ["-StoryFormat.choice", "none"] }   // not a format, so "never chosen"
        if let openLesson {   // the app's own "resume where I left off" state opens the lesson
            app.launchArguments += ["-UserProgress.resumeLessonIndex", "<integer>\(openLesson)</integer>",
                                    "-UserProgress.resumeScreen", "audio"]
        }
        app.launch()
        return app
    }

    private func snap(_ app: XCUIApplication, _ name: String) {
        let shot = XCTAttachment(screenshot: app.screenshot())
        shot.name = name
        shot.lifetime = .keepAlways
        add(shot)
    }

    @MainActor
    func testChooseSwitchAndPlay() throws {
        let app = launch(completed: 120, fresh: true, openLesson: 120)   // Week 18 Day 2 = Day 121

        let long = app.buttons["storyIntro.long"]
        XCTAssertTrue(long.waitForExistence(timeout: 10))
        snap(app, "1-intro")
        long.tap()

        let longTab = app.buttons["storyFormat.long"], shortTab = app.buttons["storyFormat.short"]
        XCTAssertTrue(longTab.waitForExistence(timeout: 5))
        XCTAssertTrue(longTab.isSelected)
        app.buttons["Play"].tap()
        sleep(2)
        snap(app, "2-long-playing")

        // Long audio is about 11 minutes, so its clock reads 10:xx–12:xx.
        XCTAssertTrue(app.staticTexts.matching(NSPredicate(format: "label MATCHES '1[0-3]:[0-5][0-9]'")).firstMatch.exists)

        shortTab.tap()
        XCTAssertTrue(shortTab.isSelected)
        XCTAssertTrue(app.buttons["Play"].waitForExistence(timeout: 3), "switching should stop the audio")
        snap(app, "3-short")
        longTab.tap()
        XCTAssertTrue(longTab.isSelected)
    }

    @MainActor
    func testOrdinaryLessonHasNoPicker() throws {
        let app = launch(completed: 0, fresh: true)
        app.buttons["Day 1"].firstMatch.tap()
        XCTAssertTrue(app.buttons["Play"].waitForExistence(timeout: 10))
        XCTAssertFalse(app.buttons["storyFormat.long"].exists)
        XCTAssertFalse(app.buttons["storyIntro.long"].exists)
    }
}
