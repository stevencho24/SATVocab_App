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

    private let accent = AppColor.brand

    var body: some View {
        VStack(spacing: 0) {
            progressDots
                .padding(.top, Spacing.base)

            TabView(selection: $step) {
                welcomeStep.tag(0)
                howItWorksStep.tag(1)
                remindersStep.tag(2)
                permissionStep.tag(3)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .animation(.easeInOut, value: step)

            footerButton
                .padding(.horizontal, Spacing.l)
                .padding(.bottom, Spacing.l)
        }
        .background(AppColor.pageBackground)
        .interactiveDismissDisabled(true) // first-run gate: finish setup to continue
    }

    private var progressDots: some View {
        HStack(spacing: Spacing.s) {
            ForEach(0..<4, id: \.self) { i in
                Capsule()
                    .fill(dotColor(for: i))
                    .frame(width: i == step ? 24 : 8, height: 8)
            }
        }
    }

    private func dotColor(for i: Int) -> Color {
        if i == step { return AppColor.brand }
        if i < step { return AppColor.brandLight }
        return AppColor.mutedSurface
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
        }
        .buttonStyle(PrimaryButtonStyle())
    }

    // MARK: - Steps

    private var welcomeStep: some View {
        VStack(spacing: Spacing.base) {
            Spacer()
            Image("AppLogo")
                .resizable()
                .scaledToFit()
                .frame(width: 96, height: 96)
                .clipShape(RoundedRectangle(cornerRadius: 21, style: .continuous))
                .elevation(.raised)
                .accessibilityLabel("SAT Vocab")
            Text("1,000 SAT words.\n25 weeks.")
                .font(AppFont.title())
                .multilineTextAlignment(.center)
            Text("One short audio lesson and a quick exercise set every day — about 20 minutes. Show up daily, keep your streak, earn real rewards.")
                .font(AppFont.body())
                .foregroundStyle(AppColor.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, Spacing.s)
            Spacer()
        }
        .padding(.horizontal, Spacing.l)
    }

    /// Informative "how it works" tour — demos the three core functions:
    /// 1) hands-free audio, 2) exercises, 3) progress & sharing. Illustrations
    /// depict each function (generated to match the app's pastel palette).
    private var howItWorksStep: some View {
        VStack(spacing: Spacing.base) {
            Spacer(minLength: Spacing.base)
            VStack(spacing: Spacing.s) {
                Text("How it works")
                    .font(AppFont.title())
                    .multilineTextAlignment(.center)
                Text("Three quick steps, every day.")
                    .font(AppFont.body())
                    .foregroundStyle(AppColor.textSecondary)
                    .multilineTextAlignment(.center)
            }

            VStack(spacing: Spacing.m) {
                featureRow("onboarding-listen", 1, "Listen, hands-free",
                           "A short daily audio lesson teaches 10 new words. Headphones in — no need to watch the screen.")
                featureRow("onboarding-practice", 2, "Practice what you hear",
                           "Quick multiple-choice exercises lock them in, with instant feedback and the meaning if you miss.")
                featureRow("onboarding-progress", 3, "Track your progress",
                           "Build a streak, earn trophies toward all 1,000 words, and share your wins.")
            }
            Spacer(minLength: Spacing.base)
        }
        .padding(.horizontal, Spacing.base)
    }

    private func featureRow(_ image: String, _ number: Int, _ title: String, _ desc: String) -> some View {
        HStack(spacing: Spacing.m) {
            Image(image)
                .resizable()
                .scaledToFit()
                .frame(width: 76, height: 76)
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: Spacing.s) {
                    Text("\(number)")
                        .font(AppFont.caption(.bold))
                        .foregroundStyle(.white)
                        .frame(width: 20, height: 20)
                        .background(Circle().fill(AppColor.brand))
                    Text(title)
                        .font(AppFont.headline())
                        .foregroundStyle(AppColor.textPrimary)
                }
                Text(desc)
                    .font(AppFont.footnote())
                    .foregroundStyle(AppColor.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .cardStyle()
    }

    /// One consolidated reminders step: explain how reminders behave, offer a
    /// quick preset to fill the times, then let them fine-tune the same windows.
    private var remindersStep: some View {
        VStack(spacing: Spacing.base) {
            Spacer(minLength: Spacing.s)
            VStack(spacing: Spacing.s) {
                Text("When should we remind you?")
                    .font(AppFont.title())
                    .multilineTextAlignment(.center)
                Text("We'll send a gentle nudge until you finish the day's lesson — then reminders go quiet. Tap a preset to fill the times, then tweak any of them.")
                    .font(AppFont.body())
                    .foregroundStyle(AppColor.textSecondary)
                    .multilineTextAlignment(.center)
            }

            HStack(spacing: Spacing.s) {
                presetChip("Early bird", [(true, 6, 45), (true, 12, 30), (true, 19, 0)])
                presetChip("After school", [(false, 7, 30), (true, 15, 30), (true, 20, 0)])
                presetChip("Night owl", [(false, 7, 30), (true, 17, 0), (true, 21, 30)])
            }

            ReminderWindowsEditor(preferences: preferences)

            Spacer(minLength: Spacing.s)
        }
        .padding(.horizontal, Spacing.l)
    }

    /// Compact preset pill that fills the three windows with a starting rhythm.
    private func presetChip(_ name: String, _ times: [(enabled: Bool, hour: Int, minute: Int)]) -> some View {
        let selected = presetMatchesCurrent(times)
        return Button {
            for (i, t) in times.enumerated() where i < preferences.windows.count {
                preferences.windows[i].enabled = t.enabled
                preferences.windows[i].hour = t.hour
                preferences.windows[i].minute = t.minute
            }
        } label: {
            Text(name)
                .font(AppFont.footnote(.semibold))
                .foregroundStyle(selected ? .white : AppColor.textSecondary)
                .frame(maxWidth: .infinity)
                .padding(.vertical, Spacing.s)
                .background(Capsule().fill(selected ? AppColor.brand : AppColor.cardBackground))
                .overlay(Capsule().stroke(AppColor.hairline, lineWidth: selected ? 0 : 1))
        }
        .buttonStyle(.plain)
    }

    /// Purely visual: is this preset the one currently reflected in the windows?
    private func presetMatchesCurrent(_ times: [(enabled: Bool, hour: Int, minute: Int)]) -> Bool {
        for (i, t) in times.enumerated() where i < preferences.windows.count {
            let w = preferences.windows[i]
            if w.enabled != t.enabled || w.hour != t.hour || w.minute != t.minute {
                return false
            }
        }
        return true
    }

    private var permissionStep: some View {
        stepLayout(
            icon: "bell.badge.fill",
            title: "One tap to stay on track",
            body: "Allow notifications so your reminders can reach you. Everything stays on your phone — no accounts, no tracking, and reminders go quiet the moment today's lesson is done."
        )
    }

    private func stepLayout(icon: String, title: String, body bodyText: String) -> some View {
        VStack(spacing: Spacing.base) {
            Spacer()
            HeroIcon(systemName: icon,
                     size: HeroIconSize.screen,
                     color: accent)
            Text(title)
                .font(AppFont.title())
                .multilineTextAlignment(.center)
            Text(bodyText)
                .font(AppFont.body())
                .foregroundStyle(AppColor.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, Spacing.s)
            Spacer()
        }
        .padding(.horizontal, Spacing.l)
    }
}

#Preview {
    OnboardingFlowView(preferences: ReminderPreferences())
        .environmentObject(UserProgress())
}
