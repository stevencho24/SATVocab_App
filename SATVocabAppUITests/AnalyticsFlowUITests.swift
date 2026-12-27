//
//  AnalyticsFlowUITests.swift
//  SATVocabAppUITests
//
//  Drives the student-code screen and a lesson so the PostHog events can be
//  checked end to end. Uses test code T01 so the data is marked as a test device.
//

import XCTest

final class AnalyticsFlowUITests: XCTestCase {

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testStudentCodeAndLessonEvents() throws {
        let app = XCUIApplication()
        // Skip reminder onboarding; the code screen still shows.
        app.launchArguments += ["-ReminderPreferences.onboardingCompleted", "YES"]
        app.launch()

        // Student code screen: a wrong code is rejected, T01 is accepted.
        let field = app.textFields["studentCodeField"]
        XCTAssertTrue(field.waitForExistence(timeout: 10))
        field.tap()
        field.typeText("X99")
        app.buttons["studentCodeContinue"].tap()
        XCTAssertTrue(app.staticTexts["That code doesn't look right. Check with your teacher."].waitForExistence(timeout: 3))
        field.typeText(String(repeating: XCUIKeyboardKey.delete.rawValue, count: 3) + "t01")
        app.buttons["studentCodeContinue"].tap()
        XCTAssertFalse(field.waitForExistence(timeout: 3))

        // Open Week 1 Day 1, play a few seconds, change speed, skip ahead.
        app.buttons["Day 1"].firstMatch.tap()
        let play = app.buttons["Play"]
        XCTAssertTrue(play.waitForExistence(timeout: 10))
        play.tap()
        sleep(3)
        app.buttons.matching(NSPredicate(format: "label CONTAINS '×'")).firstMatch.tap()
        app.buttons["1.5×"].tap()
        // 15-second skips to pass the 25% mark on a short test clip or move well into a real one.
        let forward = app.buttons["Forward"]
        for _ in 0..<12 where forward.exists { forward.tap() }
        sleep(3)

        // Give the SDK time to flush (debug builds send each event right away).
        sleep(5)

        // Relaunch: a device that already has a code sends `app_opened` on launch.
        app.terminate()
        app.launch()
        XCTAssertFalse(app.textFields["studentCodeField"].waitForExistence(timeout: 3))
        sleep(5)
    }
}
