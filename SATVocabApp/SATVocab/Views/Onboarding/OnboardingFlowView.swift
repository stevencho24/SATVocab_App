//
//  OnboardingFlowView.swift
//  SAT Vocab App
//
//  SKELETON (demo-wired only — the app does not gate launch on this yet).
//  Four steps: welcome → daily rhythm preset → fine-tune the three reminder
//  windows → notification permission + finish. A rhythm preset pre-fills the
//  windows so most students never touch a time picker; the editor step is for
//  the ones who want control. Sets preferences.onboardingCompleted at the end.
//

import SwiftUI

struct OnboardingFlowView: View {
    @ObservedObject var preferences: ReminderPreferences
    @EnvironmentObject private var progress: UserProgress
    @Environment(\.dismiss) private var dismiss
    @State private var step = 0

    private let accent = Color.blue

    var body: some View {
        VStack(spacing: 0) {
            progressDots
                .padding(.top, 18)

            TabView(selection: $step) {
                welcomeStep.tag(0)
                rhythmStep.tag(1)
                windowsStep.tag(2)
                permissionStep.tag(3)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .animation(.easeInOut, value: step)

            footerButton
                .padding(.horizontal, 24)
                .padding(.bottom, 28)
        }
        .background(Color(.systemGroupedBackground))
        .interactiveDismissDisabled(false) // skeleton: allow escaping the demo
    }

    private var progressDots: some View {
        HStack(spacing: 8) {
            ForEach(0..<4, id: \.self) { i in
                Capsule()
                    .fill(i <= step ? accent : Color(.systemGray4))
                    .frame(width: i == step ? 24 : 8, height: 8)
            }
        }
    }

    private var footerButton: some View {
        Button {
            if step < 3 {
                step += 1
            } else {
                Task {
                    _ = await ReminderScheduler.shared.requestPermission()
                    ReminderScheduler.shared.refresh(preferences: preferences, progress: progress)
                    preferences.onboardingCompleted = true
                    dismiss()
                }
            }
        } label: {
            Text(step < 3 ? "Continue" : "Enable reminders & start")
                .font(.headline)
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(RoundedRectangle(cornerRadius: 14).fill(accent))
        }
    }

    // MARK: - Steps

    private var welcomeStep: some View {
        stepLayout(
            icon: "graduationcap.fill",
            title: "1,000 SAT words.\n25 weeks.",
            body: "One short audio lesson and a quick exercise set every day — about 20 minutes. Show up daily, keep your streak, earn real rewards."
        )
    }

    private var rhythmStep: some View {
        VStack(spacing: 18) {
            Spacer()
            Text("When do you usually have 20 minutes?")
                .font(.title2.weight(.bold))
                .multilineTextAlignment(.center)
            Text("We'll remind you at the right moments. Pick what fits — you can fine-tune next.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

            VStack(spacing: 10) {
                rhythmPreset("Early bird", "sunrise.fill", [(true, 6, 45), (true, 12, 30), (true, 19, 0)])
                rhythmPreset("After school", "backpack.fill", [(false, 7, 30), (true, 15, 30), (true, 20, 0)])
                rhythmPreset("Night owl", "moon.stars.fill", [(false, 7, 30), (true, 17, 0), (true, 21, 30)])
            }
            Spacer()
        }
        .padding(.horizontal, 24)
    }

    private func rhythmPreset(_ name: String, _ icon: String, _ times: [(enabled: Bool, hour: Int, minute: Int)]) -> some View {
        Button {
            for (i, t) in times.enumerated() where i < preferences.windows.count {
                preferences.windows[i].enabled = t.enabled
                preferences.windows[i].hour = t.hour
                preferences.windows[i].minute = t.minute
            }
            step = 2
        } label: {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .foregroundStyle(accent)
                    .frame(width: 28)
                Text(name)
                    .font(.headline)
                    .foregroundStyle(.primary)
                Spacer()
                Text(times.filter(\.enabled).map { String(format: "%d:%02d", $0.hour, $0.minute) }.joined(separator: " · "))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .padding(16)
            .background(RoundedRectangle(cornerRadius: 14).fill(Color(.secondarySystemGroupedBackground)))
        }
    }

    private var windowsStep: some View {
        VStack(spacing: 18) {
            Spacer()
            Text("Your reminder windows")
                .font(.title2.weight(.bold))
            Text("Up to three nudges a day. They stop as soon as you finish your lesson.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            ReminderWindowsEditor(preferences: preferences)
            Spacer()
        }
        .padding(.horizontal, 24)
    }

    private var permissionStep: some View {
        stepLayout(
            icon: "bell.badge.fill",
            title: "One tap to stay on track",
            body: "Allow notifications so your reminders can reach you. Everything stays on your phone — no accounts, no tracking, and reminders go quiet the moment today's lesson is done."
        )
    }

    private func stepLayout(icon: String, title: String, body bodyText: String) -> some View {
        VStack(spacing: 20) {
            Spacer()
            Image(systemName: icon)
                .font(.system(size: 64))
                .foregroundStyle(accent)
            Text(title)
                .font(.largeTitle.weight(.bold))
                .multilineTextAlignment(.center)
            Text(bodyText)
                .font(.body)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 8)
            Spacer()
        }
        .padding(.horizontal, 24)
    }
}

#Preview {
    OnboardingFlowView(preferences: ReminderPreferences())
        .environmentObject(UserProgress())
}
