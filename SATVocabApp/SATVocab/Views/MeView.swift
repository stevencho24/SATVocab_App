//
//  MeView.swift
//  SAT Vocab App
//
//  Me tab: Mission, About Us, Privacy, Reset Progress, Contact Us. Section headers with content below.
//

import SwiftUI

struct MeView: View {
    @ObservedObject var progress: UserProgress
    @EnvironmentObject private var reminderPreferences: ReminderPreferences
    @AppStorage("appearanceMode") private var appearanceMode: AppearanceMode = .system
    @State private var showResetConfirmation = false

    // Debug mode entry
    @State private var showDebugEntry = false
    @State private var debugPassword = ""
    @State private var showWrongPassword = false

    var body: some View {
        NavigationStack {
            List {
                Section("Your Progress") {
                    StreakCalendarView(completedDays: progress.completedDays, frozenDays: progress.frozenDays)
                        .padding(.vertical, Spacing.s)
                    if progress.streakFreezes > 0 || !progress.frozenDays.isEmpty {
                        Label {
                            Text("\(progress.streakFreezes) streak freeze\(progress.streakFreezes == 1 ? "" : "s") held")
                        } icon: {
                            Image(systemName: "snowflake")
                                .foregroundStyle(AppColor.freeze)
                        }
                        .font(AppFont.caption())
                        .foregroundStyle(AppColor.textSecondary)
                    }
                }
                Section("Reminders") {
                    NavigationLink {
                        ReminderSettingsView(preferences: reminderPreferences)
                    } label: {
                        Label("Daily reminders", systemImage: "bell.badge")
                    }
                }
                Section("Appearance") {
                    Picker("Theme", selection: $appearanceMode) {
                        ForEach(AppearanceMode.allCases) { mode in
                            Text(mode.label).tag(mode)
                        }
                    }
                    .pickerStyle(.segmented)
                }
                Section("Mission") {
                    Text("Master 1,000 SAT vocabulary words in 25 weeks with daily audio lessons and exercises. Build a streak and earn rewards.")
                        .font(AppFont.footnote())
                        .foregroundStyle(AppColor.textSecondary)
                }
                Section("About Us") {
                    Text("SAT Vocab App helps students prepare for the SAT with structured, audio-centric lessons and spaced review.")
                        .font(AppFont.footnote())
                        .foregroundStyle(AppColor.textSecondary)
                }
                Section("Privacy") {
                    Text("Your progress is stored locally on your device. We do not collect or share personal data.")
                        .font(AppFont.footnote())
                        .foregroundStyle(AppColor.textSecondary)
                }
                Section("Reset Progress") {
                    Text("Clear all progress: completed lessons, streak, and audio playback state. You will need to start over.")
                        .font(AppFont.footnote())
                        .foregroundStyle(AppColor.textSecondary)
                    Button("Reset Progress", role: .destructive) {
                        showResetConfirmation = true
                    }
                    .foregroundStyle(AppColor.danger)
                }
                Section("Feedback") {
                    Text("Help us improve the app. Your answers are optional but very helpful.")
                        .font(AppFont.footnote())
                        .foregroundStyle(AppColor.textSecondary)
                    Link(destination: URL(string: "https://docs.google.com/forms/d/e/1FAIpQLSdbkTWoigl_PNarKJQsVz_tD6F9-PDhGuW4FTLI7ZOuenUIUQ/viewform?usp=sharing&ouid=112633602950733678192")!) {
                        Label("Take the feedback survey", systemImage: "square.and.pencil")
                    }
                }
                Section("Contact Us") {
                    Text("For support or feedback, contact us at support@satvocabapp.example.com")
                        .font(AppFont.footnote())
                        .foregroundStyle(AppColor.textSecondary)
                }

                // Debug mode toggle (subtle, bottom of list)
                Section {
                    if progress.debugModeEnabled {
                        Label("Debug Mode Active", systemImage: "ladybug.fill")
                            .font(AppFont.footnote())
                            .foregroundStyle(AppColor.warningText)
                    } else {
                        Button("Enable Debug Mode") {
                            debugPassword = ""
                            showDebugEntry = true
                        }
                        .font(AppFont.footnote())
                        .foregroundStyle(AppColor.textSecondary)
                    }
                }
            }
            .navigationTitle("Me")
            .navigationBarTitleDisplayMode(.inline)
            // DEBUG banner pinned below the nav bar
            .safeAreaInset(edge: .top, spacing: 0) {
                if progress.debugModeEnabled {
                    Banner(tint: AppColor.warningTint, textColor: AppColor.warningText) {
                        HStack(spacing: Spacing.s) {
                            Image(systemName: "ladybug.fill")
                            Text("DEBUG MODE: tap any day to jump there")
                                .fontWeight(.semibold)
                        }
                        .font(AppFont.caption())
                        .frame(maxWidth: .infinity)
                    }
                }
            }
            .alert("Are you sure?", isPresented: $showResetConfirmation) {
                Button("Cancel", role: .cancel) { }
                Button("Reset", role: .destructive) {
                    progress.resetProgress()
                }
            } message: {
                Text("This will clear all your progress. You cannot undo this.")
            }
            .alert("Wrong password", isPresented: $showWrongPassword) {
                Button("OK", role: .cancel) { }
            } message: {
                Text("Incorrect developer password.")
            }
            .sheet(isPresented: $showDebugEntry) {
                DebugPasswordSheet(password: $debugPassword) {
                    showDebugEntry = false
                    if debugPassword == "Stuttgart" {
                        progress.debugModeEnabled = true
                    } else {
                        showWrongPassword = true
                    }
                } onCancel: {
                    showDebugEntry = false
                }
            }
        }
    }
}

// MARK: - Password entry sheet

private struct DebugPasswordSheet: View {
    @Binding var password: String
    var onConfirm: () -> Void
    var onCancel: () -> Void

    var body: some View {
        NavigationStack {
            VStack(spacing: Spacing.l) {
                HeroIcon(systemName: "ladybug.fill",
                         size: HeroIconSize.sheet,
                         color: AppColor.warningText)
                Text("Developer Access")
                    .font(AppFont.title())
                SecureField("Password", text: $password)
                    .textFieldStyle(.roundedBorder)
                    .padding(.horizontal)
                    .onSubmit(onConfirm)
            }
            .padding(.top, Spacing.xl)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", action: onCancel)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Unlock", action: onConfirm)
                        .fontWeight(.bold)
                }
            }
        }
        .presentationDetents([.height(280)])
    }
}

#Preview {
    MeView(progress: UserProgress())
        .environmentObject(ReminderPreferences())
}
