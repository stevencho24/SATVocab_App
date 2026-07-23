//
//  AchievementDemoGallery.swift
//  SAT Vocab App
//
//  DEMO ONLY — remove before release. Gallery of every shareable achievement
//  (docs/achievements.md) with sample data: tap a row to play its full-screen
//  celebration and feel the card. Also embeds the streak calendar widget with
//  sample data. Launch args: `-shareCardDemo` opens this gallery,
//  `-demoAchievement <index>` jumps straight to a card.
//

import SwiftUI

struct AchievementDemoGallery: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var progress: UserProgress
    @StateObject private var preferences = ReminderPreferences()
    @State private var selected: DemoItem?
    @State private var showOnboarding = false
    @State private var freezeFeedback: String?

    struct DemoItem: Identifiable {
        let id: Int
        let title: String
        let icon: String
        let achievement: Achievement
    }

    /// Sample completion history: a believable month — current 6-day run plus
    /// scattered earlier days with a few gaps.
    static let sampleDays: Set<Date> = {
        let cal = Calendar.current
        let today = cal.startOfDay(for: Date())
        let offsets = [0, 1, 2, 3, 4, 5, 8, 9, 10, 12, 13, 15, 16, 17, 18, 21, 22, 24]
        return Set(offsets.compactMap { cal.date(byAdding: .day, value: -$0, to: today) })
    }()

    /// Sample frozen days: the gaps in the run above that a freeze covered.
    static let sampleFrozenDays: Set<Date> = {
        let cal = Calendar.current
        let today = cal.startOfDay(for: Date())
        return Set([6, 11].compactMap { cal.date(byAdding: .day, value: -$0, to: today) })
    }()

    static let demoItems: [DemoItem] = {
        let groups = LessonGroup.allGroups(totalLessons: 175)
        return [
            DemoItem(id: 0, title: "Day complete", icon: "checkmark.circle.fill",
                     achievement: .lessonComplete(group: groups[1], dayNumber: 9, streakCount: 2)),
            DemoItem(id: 1, title: "First lesson", icon: "sparkles",
                     achievement: .lessonComplete(group: groups[0], dayNumber: 1, streakCount: 1)),
            DemoItem(id: 2, title: "Perfect lesson (100%)", icon: "star.circle.fill",
                     achievement: .perfectLesson(group: groups[2], dayNumber: 16, streakCount: 4)),
            DemoItem(id: 3, title: "Week complete", icon: "flag.checkered",
                     achievement: .weekComplete(group: groups[0], streakCount: 7)),
            DemoItem(id: 4, title: "Review week conquered", icon: "book.fill",
                     achievement: .weekComplete(group: groups[4], streakCount: 7)),
            DemoItem(id: 5, title: "7-day streak → coupon", icon: "gift.fill",
                     achievement: .couponEarned(streakCount: 7)),
            DemoItem(id: 6, title: "30-day streak", icon: "flame.fill",
                     achievement: .streakMilestone(days: 30)),
            DemoItem(id: 7, title: "100 words", icon: "textformat.abc",
                     achievement: .wordsMilestone(words: 100, streakCount: 9)),
            DemoItem(id: 8, title: "500 words — halfway", icon: "gauge.with.needle",
                     achievement: .wordsMilestone(words: 500, streakCount: 12)),
            DemoItem(id: 9, title: "Curriculum complete", icon: "graduationcap.fill",
                     achievement: .curriculumComplete(streakCount: 25)),
            DemoItem(id: 10, title: "Monthly recap (calendar)", icon: "calendar",
                     achievement: .monthlyRecap(completedDays: sampleDays, month: Date(), streakCount: 6)),
        ]
    }()

    var body: some View {
        NavigationStack {
            List {
                Section("Achievement cards — tap to play") {
                    ForEach(Self.demoItems) { item in
                        Button {
                            selected = item
                        } label: {
                            HStack(spacing: 12) {
                                Image(systemName: item.icon)
                                    .foregroundStyle(item.achievement.themeColor)
                                    .frame(width: 26)
                                Text(item.title)
                                    .foregroundStyle(.primary)
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(.tertiary)
                            }
                        }
                    }
                }
                Section("Reminders & onboarding (skeleton)") {
                    Button {
                        showOnboarding = true
                    } label: {
                        Label("Play onboarding flow", systemImage: "figure.wave")
                    }
                    NavigationLink {
                        ReminderSettingsView(preferences: preferences)
                    } label: {
                        Label("Reminder settings + test notification", systemImage: "bell.fill")
                    }
                }

                Section("Streak freezes (skeleton)") {
                    Button {
                        progress.streakFreezes += 2
                        freezeFeedback = "Now holding \(progress.streakFreezes) freezes"
                    } label: {
                        Label("Grant 2 streak freezes", systemImage: "snowflake")
                    }
                    Button {
                        let cal = Calendar.current
                        if let yesterday = cal.date(byAdding: .day, value: -1, to: cal.startOfDay(for: Date())) {
                            progress.frozenDays.insert(yesterday)
                            freezeFeedback = "Yesterday marked frozen — check the Me-tab calendar"
                        }
                    } label: {
                        Label("Simulate a frozen day (yesterday)", systemImage: "calendar.badge.exclamationmark")
                    }
                    if let freezeFeedback {
                        Text(freezeFeedback)
                            .font(.caption)
                            .foregroundStyle(.cyan)
                    }
                }

                Section("Streak calendar widget (sample data)") {
                    StreakCalendarView(completedDays: Self.sampleDays, frozenDays: Self.sampleFrozenDays)
                        .padding(.vertical, 6)
                }
            }
            .navigationTitle("Shareables demo")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
        }
        .fullScreenCover(item: $selected) { item in
            AchievementCelebrationView(achievement: item.achievement)
        }
        .fullScreenCover(isPresented: $showOnboarding) {
            OnboardingFlowView(preferences: preferences)
        }
    }
}

#Preview {
    AchievementDemoGallery()
}
