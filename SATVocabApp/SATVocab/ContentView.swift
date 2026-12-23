//
//  ContentView.swift
//  SAT Vocab App
//
//  Root: tab bar (Home, Prizes, Review, Me). Progress is shared via environment.
//

import SwiftUI

/// User-selectable appearance. `.system` follows the device setting (default).
enum AppearanceMode: String, CaseIterable, Identifiable {
    case system, light, dark
    var id: String { rawValue }
    var label: String {
        switch self {
        case .system: return "Automatic"
        case .light: return "Light"
        case .dark: return "Dark"
        }
    }
    var colorScheme: ColorScheme? {
        switch self {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }
}

struct ContentView: View {
    @StateObject private var progress = UserProgress()
    @AppStorage("appearanceMode") private var appearanceMode: AppearanceMode = .system
    /// Single app-scoped source of truth for reminder windows + onboarding state.
    /// Onboarding, the Me-tab editor, and the scheduler all share this one instance
    /// so `ReminderScheduler.refresh` always sees the user's real windows.
    @StateObject private var reminderPreferences = ReminderPreferences()
    @Environment(\.scenePhase) private var scenePhase
    @State private var selection = 0
    /// Set once the student enters their code (P01–P19). Gates analytics.
    @State private var studentCode: String? = Analytics.studentCode

    var body: some View {
        TabView(selection: $selection) {
            HomepageView()
                .tabItem {
                    Label("Home", systemImage: selection == 0 ? "house.fill" : "house")
                }
                .tag(0)
            PrizesTabView()
                .tabItem {
                    Label("Prizes", systemImage: selection == 1 ? "gift.fill" : "gift")
                }
                .tag(1)
            ReviewTabView()
                .tabItem {
                    Label("Review", systemImage: selection == 2 ? "book.fill" : "book")
                }
                .tag(2)
            MeView(progress: progress)
                .tabItem {
                    Label("Me", systemImage: selection == 3 ? "person.circle.fill" : "person.circle")
                }
                .tag(3)
        }
        .tint(AppColor.brand)
        .preferredColorScheme(appearanceMode.colorScheme)
        .environmentObject(progress)
        .environmentObject(reminderPreferences)
        // First-run gate: present onboarding until it's completed. Non-skippable
        // (fullScreenCover + no skip control) so every tester sets reminder windows
        // and answers the notification permission prompt before reaching the app.
        .fullScreenCover(isPresented: Binding(
            get: { !reminderPreferences.onboardingCompleted },
            set: { _ in }
        )) {
            OnboardingFlowView(preferences: reminderPreferences)
                .environmentObject(progress)
        }
        // Student code: asked once, right after onboarding (and once for existing
        // students after they update). Analytics stay off until it's entered.
        .fullScreenCover(isPresented: Binding(
            get: { reminderPreferences.onboardingCompleted && studentCode == nil },
            set: { _ in }
        )) {
            StudentCodeView { studentCode = $0 }
        }
        // Keep the rolling notification schedule topped up: once at launch and on
        // every return to the foreground. No-op until onboarding is done (windows
        // aren't set and permission isn't asked before then).
        .task { refreshReminders(); Analytics.appBecameActive() }
        .onChange(of: scenePhase) { _, newPhase in
            if newPhase == .active { refreshReminders(); Analytics.appBecameActive() }
        }
        // Reschedule the moment a window is toggled or its time edited, so the
        // pending notifications never lag behind what the editor shows.
        .onChange(of: reminderPreferences.windows) { _, _ in refreshReminders() }
    }

    private func refreshReminders() {
        guard reminderPreferences.onboardingCompleted else { return }
        ReminderScheduler.shared.refresh(preferences: reminderPreferences, progress: progress)
    }
}

#Preview {
    ContentView()
}
