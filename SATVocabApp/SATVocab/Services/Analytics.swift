//
//  Analytics.swift
//  SAT Vocab App
//
//  Thin wrapper over PostHog. Every event the app sends goes through here so the
//  event names and properties stay in one place.
//
//  Privacy (students are minors):
//  - No names, emails or device IDs. A student is known only by the code their
//    teacher hands out (P01–P19); test devices use T01–T09.
//  - No autocapture, screen-view capture or session replay. IPs are discarded in
//    the PostHog project settings.
//  - Nothing is sent until a code has been entered.
//

import Foundation
import PostHog

enum Analytics {
    /// Project token for "SAT Vocab iOS" (PostHog project 824113). It can only send
    /// events, so it's safe to ship in the app.
    private static let projectToken = "phc_rnvvydQqRtTxWPXMzYS5eKDvot7zZUgpJPexsYmWSjog"
    private static let host = "https://us.i.posthog.com"

    // MARK: Student codes

    private static let codeKey = "analytics.studentCode"

    /// Codes the app accepts: P01–P19 for students, T01–T09 for test devices.
    static func normalizedCode(_ raw: String) -> String? {
        let code = raw.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        guard code.count == 3, let n = Int(code.dropFirst()) else { return nil }
        switch code.first {
        case "P" where (1...19).contains(n): return code
        case "T" where (1...9).contains(n): return code
        default: return nil
        }
    }

    static var studentCode: String? {
        UserDefaults.standard.string(forKey: codeKey)
    }

    // MARK: Setup

    /// Call once at launch. Does nothing visible; events are only sent after a code is set.
    static func setup() {
        let config = PostHogConfig(projectToken: projectToken, host: host)
        config.captureApplicationLifecycleEvents = true   // app opened / backgrounded, for retention
        config.captureScreenViews = false
        config.sessionReplay = false
        config.rageClickConfig.enabled = false        // no automatic tap capture of any kind
        config.captureAutocaptureElementText = false
        config.personProfiles = .identifiedOnly
        config.preloadFeatureFlags = studentCode != nil
        // No code yet: send nothing, not even the install/open lifecycle events.
        config.optOut = studentCode == nil
        #if DEBUG
        config.debug = true
        config.flushAt = 1   // send right away when testing
        #endif
        PostHogSDK.shared.setup(config)

        if let code = studentCode {
            // Opt-out state persists on disk, so opt back in explicitly.
            PostHogSDK.shared.optIn()
            identify(code)
        }
    }

    /// Saves the code and links this phone to that student in PostHog. Re-entering the
    /// same code on a new phone reconnects the same PostHog person.
    static func setStudentCode(_ code: String) {
        UserDefaults.standard.set(code, forKey: codeKey)
        PostHogSDK.shared.optIn()
        identify(code)
        capture("student_code_entered")
    }

    private static func identify(_ code: String) {
        PostHogSDK.shared.identify(code, userProperties: [
            "student_code": code,
            "is_test_device": code.hasPrefix("T"),
        ])
        PostHogSDK.shared.register(["student_code": code])
        PostHogSDK.shared.reloadFeatureFlags()
    }

    // MARK: Feature flags

    enum Flag: String {
        /// Long vs short story picker for weeks 18–19 (A/B test 1, starts Jan 4).
        case storyModePicker = "story-mode-picker"
    }

    /// Posted when flags finish downloading, so open screens can re-check `isEnabled`.
    static let flagsDidLoad = PostHogSDK.didReceiveFeatureFlags

    static func isEnabled(_ flag: Flag) -> Bool {
        PostHogSDK.shared.isFeatureEnabled(flag.rawValue)
    }

    // MARK: Events

    /// Lesson context attached to every lesson event. `format` is the story format on
    /// screen ("short" or "long"; always "short" for lessons without a long story).
    struct LessonContext {
        let week: Int        // 1-based
        let day: Int         // day in week, 1–5
        let lessonIndex: Int
        var format: String = "short"

        var properties: [String: Any] {
            ["week": week, "day": day, "lesson_index": lessonIndex, "format": format]
        }
    }

    static func capture(_ event: String, _ lesson: LessonContext? = nil, _ extra: [String: Any] = [:]) {
        guard studentCode != nil else { return }
        var props = lesson?.properties ?? [:]
        props.merge(localTimeProperties()) { _, new in new }
        props.merge(extra) { _, new in new }
        PostHogSDK.shared.capture(event, properties: props)
    }

    /// The phone's local hour (0–23) and weekday, so "what time of day do students
    /// study" doesn't depend on the PostHog project's timezone.
    static func localTimeProperties(_ date: Date = Date()) -> [String: Any] {
        let cal = Calendar.current
        return [
            "local_hour": cal.component(.hour, from: date),
            "local_weekday": cal.component(.weekday, from: date),   // 1 = Sunday … 7 = Saturday
        ]
    }

    private static var lastAppOpened: Date?

    /// Call when the app comes to the foreground. Sends `app_opened` at most once per
    /// 30 s, because launch and the first `.active` scene phase both call it.
    static func appBecameActive() {
        let now = Date()
        if let last = lastAppOpened, now.timeIntervalSince(last) < 30 { return }
        lastAppOpened = now
        capture("app_opened", nil, ["timezone": TimeZone.current.identifier])
    }
}
