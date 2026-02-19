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
    @StateObject private var progress = UserProgress()
    @State private var showPrizeSheet = false
    @State private var selectedLesson: LessonDestination? = nil
    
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
                    selectedLesson = LessonDestination(id: index)
                }
            }
            .background(Color(.systemGroupedBackground))
            .sheet(isPresented: $showPrizeSheet) {
                PrizeDetailSheet(prize: .sample)
            }
            .navigationDestination(item: $selectedLesson) { dest in
                audioLessonDestination(for: dest)
            }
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
                ReviewDayView(group: group, dayInWeek: dayInWeek) {
                    progress.completeLesson()
                    selectedLesson = nil
                }
            } else {
                AudioLessonView(
                    lessonIndex: dest.id,
                    group: group,
                    dayInWeek: dayInWeek,
                    onComplete: {
                        progress.completeLesson()
                        selectedLesson = nil
                    },
                    onBackToHome: { selectedLesson = nil }
                )
            }
        } else {
            EmptyView()
        }
    }
}

#Preview {
    HomepageView()
}
