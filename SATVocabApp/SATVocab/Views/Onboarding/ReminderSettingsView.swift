//
//  ReminderSettingsView.swift
//  SAT Vocab App
//
//  SKELETON. The three-window reminder editor — shared by the onboarding flow
//  and a standalone settings screen (reachable from the demo gallery for now;
//  final home is probably the Me tab). Shows overlap warnings live; the
//  scheduler coalesces overlapping windows regardless.
//

import SwiftUI

/// Editor for the three reminder windows: toggle + time per window.
struct ReminderWindowsEditor: View {
    @ObservedObject var preferences: ReminderPreferences

    var body: some View {
        VStack(spacing: 12) {
            ForEach($preferences.windows) { $window in
                HStack {
                    Toggle(isOn: $window.enabled) {
                        Text(window.label)
                            .font(.subheadline.weight(.semibold))
                    }
                    .toggleStyle(.switch)
                    .tint(.blue)

                    DatePicker(
                        "",
                        selection: Binding(
                            get: {
                                var comps = DateComponents()
                                comps.hour = window.hour
                                comps.minute = window.minute
                                return Calendar.current.date(from: comps) ?? Date()
                            },
                            set: { date in
                                let comps = Calendar.current.dateComponents([.hour, .minute], from: date)
                                window.hour = comps.hour ?? window.hour
                                window.minute = comps.minute ?? window.minute
                            }
                        ),
                        displayedComponents: .hourAndMinute
                    )
                    .labelsHidden()
                    .disabled(!window.enabled)
                    .opacity(window.enabled ? 1 : 0.4)
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(RoundedRectangle(cornerRadius: 12).fill(Color(.secondarySystemGroupedBackground)))
            }

            ForEach(preferences.overlapWarnings, id: \.self) { warning in
                Label(warning, systemImage: "exclamationmark.triangle.fill")
                    .font(.caption)
                    .foregroundStyle(.orange)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }
}

/// Standalone settings screen (demo entry; production home TBD — likely Me tab).
struct ReminderSettingsView: View {
    @ObservedObject var preferences: ReminderPreferences
    @EnvironmentObject private var progress: UserProgress
    @StateObject private var scheduler = ReminderScheduler.shared
    @State private var testScheduled = false

    var body: some View {
        List {
            Section("Daily reminder windows") {
                ReminderWindowsEditor(preferences: preferences)
                    .listRowBackground(Color.clear)
                    .listRowInsets(EdgeInsets())
            }
            Section {
                Text("Reminders stop for the day once you finish your lesson. Windows under \(ReminderPreferences.coalesceGapMinutes) minutes apart are merged.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Section("Demo") {
                Button {
                    Task {
                        _ = await scheduler.requestPermission()
                        scheduler.refresh(preferences: preferences, progress: progress)
                        scheduler.scheduleDemoNotification(streak: max(progress.streakCount, 3))
                        testScheduled = true
                    }
                } label: {
                    Label(testScheduled ? "Test reminder fires in ~5s…" : "Send test reminder (5s)",
                          systemImage: "bell.badge.fill")
                }
            }
        }
        .navigationTitle("Reminders")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        ReminderSettingsView(preferences: ReminderPreferences())
            .environmentObject(UserProgress())
    }
}
