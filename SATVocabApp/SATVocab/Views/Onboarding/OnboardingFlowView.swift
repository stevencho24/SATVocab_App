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
                passiveUseStep.tag(1)
                rhythmStep.tag(2)
                windowsStep.tag(3)
                permissionStep.tag(4)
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
            ForEach(0..<5, id: \.self) { i in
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
            if step < 4 {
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
            Text(step < 4 ? "Continue" : "Enable reminders & start")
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

    /// Passive-use pitch (Steven): learn while walking / commuting / at play.
    /// Big, playfully scattered kid illustrations (generated to match the palette)
    /// so the step feels lively and full rather than empty.
    private var passiveUseStep: some View {
        VStack(spacing: Spacing.base) {
            VStack(spacing: Spacing.s) {
                Text("Learn without lifting a finger")
                    .font(AppFont.title())
                    .multilineTextAlignment(.center)
                Text("Lessons are audio-first — learn while you go about your day.")
                    .font(AppFont.body())
                    .foregroundStyle(AppColor.textSecondary)
                    .multilineTextAlignment(.center)
            }
            .padding(.top, Spacing.base)

            // Scattered kids: a big overlapping cascade (top-left → right → bottom)
            // rotated for energy, so the step feels full instead of empty.
            ZStack {
                passiveKid("onboarding-walk", "On a walk", height: 200, rotation: -12)
                    .offset(x: -66, y: -104)
                passiveKid("onboarding-gym", "At play", height: 188, rotation: 13)
                    .offset(x: 78, y: 6)
                passiveKid("onboarding-commute", "On the bus", height: 205, rotation: -6)
                    .offset(x: -34, y: 120)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .padding(.horizontal, Spacing.base)
        .padding(.bottom, Spacing.s)
    }

    private func passiveKid(_ image: String, _ caption: String, height: CGFloat, rotation: Double) -> some View {
        VStack(spacing: Spacing.xs) {
            Image(image)
                .resizable()
                .scaledToFit()
                .frame(height: height)
            Text(caption)
                .font(AppFont.caption(.semibold))
                .foregroundStyle(AppColor.brandDeep)
                .padding(.horizontal, Spacing.s)
                .padding(.vertical, 3)
                .background(Capsule().fill(AppColor.brandTint))
        }
        .rotationEffect(.degrees(rotation))
    }

    private var rhythmStep: some View {
        VStack(spacing: Spacing.base) {
            Spacer()
            Text("When do you usually have 20 minutes?")
                .font(AppFont.title())
                .multilineTextAlignment(.center)
            Text("We'll remind you at the right moments. Pick what fits — you can fine-tune next.")
                .font(AppFont.body())
                .foregroundStyle(AppColor.textSecondary)
                .multilineTextAlignment(.center)

            VStack(spacing: Spacing.m) {
                rhythmPreset("Early bird", "sunrise.fill", [(true, 6, 45), (true, 12, 30), (true, 19, 0)])
                rhythmPreset("After school", "backpack.fill", [(false, 7, 30), (true, 15, 30), (true, 20, 0)])
                rhythmPreset("Night owl", "moon.stars.fill", [(false, 7, 30), (true, 17, 0), (true, 21, 30)])
            }
            Spacer()
        }
        .padding(.horizontal, Spacing.l)
    }

    private func rhythmPreset(_ name: String, _ icon: String, _ times: [(enabled: Bool, hour: Int, minute: Int)]) -> some View {
        let selected = presetMatchesCurrent(times)
        return Button {
            for (i, t) in times.enumerated() where i < preferences.windows.count {
                preferences.windows[i].enabled = t.enabled
                preferences.windows[i].hour = t.hour
                preferences.windows[i].minute = t.minute
            }
            step = 3
        } label: {
            HStack(spacing: Spacing.m) {
                Image(systemName: icon)
                    .foregroundStyle(accent)
                    .frame(width: Spacing.l)
                Text(name)
                    .font(AppFont.headline())
                    .foregroundStyle(AppColor.textPrimary)
                Spacer()
                Text(times.filter(\.enabled).map { String(format: "%d:%02d", $0.hour, $0.minute) }.joined(separator: " · "))
                    .font(AppFont.caption())
                    .foregroundStyle(AppColor.textSecondary)
            }
            .cardStyle(fill: selected ? AppColor.brandTint : AppColor.cardBackground)
            .overlay(
                RoundedRectangle(cornerRadius: Radius.card, style: .continuous)
                    .stroke(AppColor.brand, lineWidth: selected ? 2 : 0)
            )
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

    private var windowsStep: some View {
        VStack(spacing: Spacing.base) {
            Spacer()
            Text("Your reminder windows")
                .font(AppFont.title())
            Text("Up to three nudges a day. They stop as soon as you finish your lesson.")
                .font(AppFont.body())
                .foregroundStyle(AppColor.textSecondary)
                .multilineTextAlignment(.center)
            ReminderWindowsEditor(preferences: preferences)
            Spacer()
        }
        .padding(.horizontal, Spacing.l)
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
