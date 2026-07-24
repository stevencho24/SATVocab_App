//
//  ReviewDayView.swift
//  SAT Vocab App
//
//  Shown for day 6 and 7 of each week (N×7−1, N×7) and for all days in Review weeks (5, 10, 15, 20, 25).
//  No audio lesson; user goes directly to exercises.
//

import SwiftUI

struct ReviewDayView: View {
    let lessonIndex: Int
    let group: LessonGroup
    let dayInWeek: Int
    var onBackToHome: () -> Void = {}
    /// Called when the user reaches the exercise completion screen (lesson marked complete).
    var onLessonComplete: () -> Void = {}
    @Environment(\.dismiss) private var dismiss

    @State private var showExerciseView = false

    var body: some View {
        VStack(spacing: Spacing.l) {
            HeroIcon(systemName: group.imageName,
                     size: HeroIconSize.screen,
                     color: group.theme.deep,
                     circleFill: group.theme.tint)
            Text("Review Day")
                .font(AppFont.display())
                .foregroundStyle(AppColor.textPrimary)
            Text("No audio lesson today. Continue to exercises.")
                .font(AppFont.body())
                .foregroundStyle(AppColor.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            Button("Continue to exercises") {
                showExerciseView = true
            }
            .buttonStyle(PrimaryButtonStyle(fill: group.theme.base))
            .padding(.horizontal, Spacing.l)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(AppColor.pageBackground)
        .navigationTitle("Week \(group.id + 1): \(group.name) Day \(dayInWeek)")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.hidden, for: .tabBar)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Done") {
                    dismiss()
                }
                .foregroundStyle(AppColor.textPrimary)
            }
        }
        .background {
            NavigationLink(
                destination: ExerciseView(
                    lessonIndex: lessonIndex,
                    group: group,
                    dayInWeek: dayInWeek,
                    onBackToHome: onBackToHome,
                    onLessonComplete: onLessonComplete
                ),
                isActive: $showExerciseView
            ) {
                EmptyView()
            }
        }
    }
}
