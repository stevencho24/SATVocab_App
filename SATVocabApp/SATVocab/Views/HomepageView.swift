//
//  HomepageView.swift
//  SAT Vocab App
//
//  Duolingo-style homepage: top bar, soft-edge tab, scrollable lesson path (groups of 7 circles).
//

import SwiftUI
import UIKit

struct LessonDestination: Identifiable, Hashable {
    let id: Int
}

struct HomepageView: View {
    @EnvironmentObject var progress: UserProgress
    @Environment(\.scenePhase) private var scenePhase
    @State private var showPrizeSheet = false
    /// DEMO ONLY: gallery of shareable achievement cards + calendar widget. Remove before release.
    @State private var showShareCardDemo = false
    /// DEMO ONLY: `-demoAchievement <index>` jumps straight to one card's celebration.
    @State private var launchDemoAchievement: Achievement? = nil
    /// DEMO ONLY: `-demoOnboarding` plays the onboarding flow.
    @State private var showOnboardingDemo = false
    @StateObject private var demoPreferences = ReminderPreferences()
    @State private var selectedLesson: LessonDestination? = nil
    /// When set, navigation destination shows ExerciseView for this lesson (resume after app became active).
    @State private var resumeToExerciseLessonId: Int? = nil
    
    private let totalLessons = 175
    private var groups: [LessonGroup] {
        LessonGroup.allGroups(totalLessons: totalLessons)
    }
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                TopBarView(progress: progress)
                
                SoftEdgeTabView(
                    currentWeek: progress.currentWeek,
                    currentTopic: currentGroupTopicName,
                    daysToPrize: daysToNextPrize
                ) {
                    showPrizeSheet = true
                }
                .padding(.top, 8)
                
                LessonPathView(
                    progress: progress,
                    groups: groups
                ) { index in
                    // In debug mode: instantly mark all days up to this one as complete
                    // so the lesson is unlocked, then open it normally.
                    if progress.debugModeEnabled {
                        progress.jumpToDay(index)
                    }
                    selectedLesson = LessonDestination(id: index)
                }
            }
            .background(Color(.systemGroupedBackground))
            // DEMO ONLY: floating button to preview the share card. Remove before release.
            .overlay(alignment: .bottomTrailing) {
                Button {
                    showShareCardDemo = true
                } label: {
                    Label("Share demo", systemImage: "square.and.arrow.up")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 10)
                        .background(Capsule().fill(.indigo))
                        .shadow(color: .black.opacity(0.2), radius: 6, y: 3)
                }
                .padding(.trailing, 16)
                .padding(.bottom, 12)
            }
            // DEMO ONLY: `-shareCardDemo` opens the gallery; `-demoAchievement <index>` jumps to a card;
            // `-demoOnboarding` plays the onboarding flow.
            .onAppear {
                let args = ProcessInfo.processInfo.arguments
                if let flag = args.firstIndex(of: "-demoAchievement"), args.indices.contains(flag + 1),
                   let index = Int(args[flag + 1]), AchievementDemoGallery.demoItems.indices.contains(index) {
                    launchDemoAchievement = AchievementDemoGallery.demoItems[index].achievement
                } else if args.contains("-demoOnboarding") {
                    showOnboardingDemo = true
                } else if args.contains("-shareCardDemo") {
                    showShareCardDemo = true
                }
            }
            .fullScreenCover(isPresented: $showOnboardingDemo) {
                OnboardingFlowView(preferences: demoPreferences)
            }
            .fullScreenCover(isPresented: Binding(
                get: { launchDemoAchievement != nil },
                set: { if !$0 { launchDemoAchievement = nil } }
            )) {
                if let achievement = launchDemoAchievement {
                    AchievementCelebrationView(achievement: achievement)
                }
            }
            .sheet(isPresented: $showPrizeSheet) {
                PrizeDetailSheet(prize: progress.nextPrize, daysToCoupon: progress.daysToCoupon)
            }
            .sheet(isPresented: $showShareCardDemo) {
                AchievementDemoGallery()
            }
            .navigationDestination(item: $selectedLesson) { dest in
                destinationView(for: dest)
                    .onAppear { resumeToExerciseLessonId = nil }
            }
            .onChange(of: scenePhase) { _, newPhase in
                switch newPhase {
                case .background:
                    progress.saveResumeContextFromCurrentContext()
                case .active:
                    guard let (idx, screen) = progress.loadResumeContext() else { return }
                    progress.clearResumeContext()
                    switch screen {
                    case .audio:
                        selectedLesson = LessonDestination(id: idx)
                        resumeToExerciseLessonId = nil
                    case .exercise:
                        if idx == progress.nextLessonIndex {
                            selectedLesson = LessonDestination(id: idx)
                            resumeToExerciseLessonId = idx
                        } else {
                            selectedLesson = nil
                        }
                    }
                default:
                    break
                }
            }
        }
    }

    @ViewBuilder
    private func destinationView(for dest: LessonDestination) -> some View {
        let groupIndex = min(dest.id / 7, groups.count - 1)
        let dayInWeek = (dest.id % 7) + 1
        if groupIndex >= 0, groupIndex < groups.count {
            let group = groups[groupIndex]
            if let rid = resumeToExerciseLessonId, dest.id == rid {
                ExerciseView(
                    lessonIndex: dest.id,
                    group: group,
                    dayInWeek: dayInWeek,
                    onBackToHome: { selectedLesson = nil },
                    onLessonComplete: { progress.completeLesson() }
                )
            } else {
                audioLessonDestination(for: dest)
            }
        } else {
            EmptyView()
        }
    }
    
    /// Topic name for the current week (theme or "First Review Week", etc.) from the lesson groups.
    private var currentGroupTopicName: String {
        let weekIndex = progress.currentWeek - 1
        guard weekIndex >= 0, weekIndex < groups.count else { return "New words" }
        return groups[weekIndex].topicName
    }
    
    private var daysToNextPrize: Int {
        let inWeek = progress.streakCount
        return max(0, 7 - inWeek)
    }

    /// Review days: day 6 and 7 of each week (N×7−1, N×7) and all days in Review weeks (5, 10, 15, 20, 25). Skip audio; go to exercises.
    private func isReviewDay(group: LessonGroup, dayInWeek: Int) -> Bool {
        group.isReviewWeek || dayInWeek == 6 || dayInWeek == 7
    }

    /// Derives group and day-in-week from lesson index. Shows ReviewDayView for review days, AudioLessonView otherwise.
    @ViewBuilder
    private func audioLessonDestination(for dest: LessonDestination) -> some View {
        let groupIndex = min(dest.id / 7, groups.count - 1)
        let dayInWeek = (dest.id % 7) + 1
        if groupIndex >= 0, groupIndex < groups.count {
            let group = groups[groupIndex]
            if isReviewDay(group: group, dayInWeek: dayInWeek) {
                ReviewDayView(
                    lessonIndex: dest.id,
                    group: group,
                    dayInWeek: dayInWeek,
                    onBackToHome: { selectedLesson = nil },
                    onLessonComplete: { progress.completeLesson() }
                )
            } else {
                AudioLessonView(
                    lessonIndex: dest.id,
                    group: group,
                    dayInWeek: dayInWeek,
                    onComplete: { },
                    onBackToHome: { selectedLesson = nil },
                    onLessonComplete: { progress.completeLesson() }
                )
            }
        } else {
            EmptyView()
        }
    }
}

#Preview {
    HomepageView()
        .environmentObject(UserProgress())
}
