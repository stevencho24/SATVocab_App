//
//  ReminderPreferences.swift
//  SAT Vocab App
//
//  SKELETON (demo-wired only). Three daily reminder windows chosen during
//  onboarding — each toggleable with its own time. Overlap policy: enabled
//  windows less than 90 minutes apart are coalesced at scheduling time (the
//  earliest wins); the UI surfaces a warning instead of blocking.
//  Persists to UserDefaults like the rest of app state.
//

import Foundation

struct ReminderWindow: Codable, Identifiable, Equatable {
    let id: Int
    var enabled: Bool
    var hour: Int
    var minute: Int

    /// Derived from the chosen hour so the name follows the time. A stored
    /// label kept saying "Afternoon" after the user picked a morning time
    /// (Steven's NY-test feedback).
    var label: String {
        switch hour {
        case 5..<12: return "Morning"
        case 12..<17: return "Afternoon"
        case 17..<21: return "Evening"
        default: return "Night"
        }
    }

    var minutesSinceMidnight: Int { hour * 60 + minute }

    var timeString: String {
        var comps = DateComponents()
        comps.hour = hour
        comps.minute = minute
        let date = Calendar.current.date(from: comps) ?? Date()
        return date.formatted(date: .omitted, time: .shortened)
    }
}

final class ReminderPreferences: ObservableObject {
    private static let kWindows = "ReminderPreferences.windows"
    private static let kOnboardingCompleted = "ReminderPreferences.onboardingCompleted"

    /// Two enabled windows within this gap are treated as one reminder.
    static let coalesceGapMinutes = 90

    @Published var windows: [ReminderWindow] {
        didSet { save() }
    }

    /// Set when the onboarding flow finishes. The app does NOT gate on this
    /// yet (skeleton) — wiring it into launch is a follow-up.
    @Published var onboardingCompleted: Bool {
        didSet { UserDefaults.standard.set(onboardingCompleted, forKey: Self.kOnboardingCompleted) }
    }

    /// Peak free-time hours (4pm / 8pm / 10pm local) — per Steven's PR#1 feedback.
    /// Frequency/content/timing are flagged for an A/B test; these are the v1 defaults.
    static let defaultWindows: [ReminderWindow] = [
        ReminderWindow(id: 0, enabled: true, hour: 16, minute: 0),
        ReminderWindow(id: 1, enabled: true, hour: 20, minute: 0),
        ReminderWindow(id: 2, enabled: true, hour: 22, minute: 0),
    ]

    init() {
        if let data = UserDefaults.standard.data(forKey: Self.kWindows),
           let decoded = try? JSONDecoder().decode([ReminderWindow].self, from: data) {
            self.windows = decoded
        } else {
            self.windows = Self.defaultWindows
        }
        self.onboardingCompleted = UserDefaults.standard.bool(forKey: Self.kOnboardingCompleted)
    }

    private func save() {
        guard let data = try? JSONEncoder().encode(windows) else { return }
        UserDefaults.standard.set(data, forKey: Self.kWindows)
    }

    /// Enabled windows sorted by time, with any window closer than
    /// `coalesceGapMinutes` to the previously kept one dropped.
    /// This is what the scheduler actually schedules.
    var coalescedWindows: [ReminderWindow] {
        let sorted = windows.filter(\.enabled).sorted { $0.minutesSinceMidnight < $1.minutesSinceMidnight }
        var kept: [ReminderWindow] = []
        for window in sorted {
            if let last = kept.last,
               window.minutesSinceMidnight - last.minutesSinceMidnight < Self.coalesceGapMinutes {
                continue
            }
            kept.append(window)
        }
        return kept
    }

    /// Human-readable overlap warnings for the settings/onboarding UI.
    var overlapWarnings: [String] {
        let sorted = windows.filter(\.enabled).sorted { $0.minutesSinceMidnight < $1.minutesSinceMidnight }
        var warnings: [String] = []
        for (a, b) in zip(sorted, sorted.dropFirst()) {
            if b.minutesSinceMidnight - a.minutesSinceMidnight < Self.coalesceGapMinutes {
                warnings.append("\(a.label) and \(b.label) are under \(Self.coalesceGapMinutes) min apart, so only \(a.label) will fire.")
            }
        }
        return warnings
    }
}
