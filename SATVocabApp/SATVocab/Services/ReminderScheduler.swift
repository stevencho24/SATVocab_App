//
//  ReminderScheduler.swift
//  SAT Vocab App
//
//  SKELETON (demo-wired only). Local notifications — no server, fully offline.
//  Schedules each coalesced reminder window as individual (non-repeating)
//  notifications for the next few days, so a single day can be skipped once
//  the daily lesson is done ("reminders cease when the requirement is met").
//  Repeating triggers can't skip one day, hence the rolling window.
//
//  Production wiring (follow-up, not done here): call `refresh` on app
//  launch, on scenePhase.active, and from completeLesson(); ask permission
//  after the first lesson completion (peak-reward moment), not at launch.
//

import Foundation
import UserNotifications

final class ReminderScheduler: NSObject, ObservableObject, UNUserNotificationCenterDelegate {
    static let shared = ReminderScheduler()

    /// How many days ahead the rolling schedule covers. Refreshing on every
    /// app open keeps the horizon topped up.
    private static let horizonDays = 4
    private static let idPrefix = "reminder."

    @Published var permissionGranted: Bool = false

    private override init() {
        super.init()
        // Delegate so banners show while the app is foregrounded (demo-friendly).
        UNUserNotificationCenter.current().delegate = self
    }

    func requestPermission() async -> Bool {
        let granted = (try? await UNUserNotificationCenter.current()
            .requestAuthorization(options: [.alert, .sound, .badge])) ?? false
        await MainActor.run { permissionGranted = granted }
        return granted
    }

    /// Rebuild the rolling schedule: clear our pending reminders, then for the
    /// next `horizonDays` days schedule each coalesced window — skipping today
    /// entirely if today's lesson is already done.
    func refresh(preferences: ReminderPreferences, progress: UserProgress) {
        let center = UNUserNotificationCenter.current()
        center.getPendingNotificationRequests { pending in
            let ours = pending.map(\.identifier).filter { $0.hasPrefix(Self.idPrefix) }
            center.removePendingNotificationRequests(withIdentifiers: ours)

            let cal = Calendar.current
            let today = cal.startOfDay(for: Date())
            let doneToday = progress.completedDays.contains(today)
            let windows = preferences.coalescedWindows

            for dayOffset in 0..<Self.horizonDays {
                if dayOffset == 0 && doneToday { continue }
                guard let day = cal.date(byAdding: .day, value: dayOffset, to: today) else { continue }
                for (index, window) in windows.enumerated() {
                    var comps = cal.dateComponents([.year, .month, .day], from: day)
                    comps.hour = window.hour
                    comps.minute = window.minute
                    guard let fireDate = cal.date(from: comps), fireDate > Date() else { continue }

                    let content = UNMutableNotificationContent()
                    content.title = "SAT Vocab"
                    content.body = Self.copy(windowIndex: index, of: windows.count, streak: progress.streakCount)
                    content.sound = .default

                    let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: false)
                    let id = "\(Self.idPrefix)\(dayOffset).\(window.id)"
                    center.add(UNNotificationRequest(identifier: id, content: content, trigger: trigger))
                }
            }
        }
    }

    /// Streak-aware copy; the last window of the day gets the "last call" nudge.
    static func copy(windowIndex: Int, of windowCount: Int, streak: Int) -> String {
        let isLastOfDay = windowIndex == windowCount - 1
        if streak > 0 {
            return isLastOfDay
                ? "Last call! Your \(streak)-day streak ends at midnight 🔥"
                : "🔥 \(streak)-day streak on the line — 10 minutes keeps it alive."
        }
        return isLastOfDay
            ? "Still time today — start your streak with one lesson."
            : "Your 10 words are waiting. Today's lesson takes ~20 minutes."
    }

    /// DEMO ONLY: fires a sample reminder a few seconds from now so the flow
    /// can be felt without waiting for a real window.
    func scheduleDemoNotification(streak: Int, after seconds: TimeInterval = 5) {
        let content = UNMutableNotificationContent()
        content.title = "SAT Vocab"
        content.body = Self.copy(windowIndex: 0, of: 3, streak: streak)
        content.sound = .default
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: seconds, repeats: false)
        UNUserNotificationCenter.current().add(
            UNNotificationRequest(identifier: "\(Self.idPrefix)demo", content: content, trigger: trigger)
        )
    }

    // MARK: - UNUserNotificationCenterDelegate

    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                willPresent notification: UNNotification,
                                withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler([.banner, .sound])
    }
}
