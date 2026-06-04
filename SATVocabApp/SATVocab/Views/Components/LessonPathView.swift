//
//  LessonPathView.swift
//  SAT Vocab App
//
//  Scrollable path of groups (7 circles each). Each group: theme, name, color, image; clearly separated.
//

import SwiftUI
import UIKit

struct LessonPathView: View {
    @ObservedObject var progress: UserProgress
    let groups: [LessonGroup]
    var onLessonTap: (Int) -> Void = { _ in }
    
    var body: some View {
        ScrollView(.vertical, showsIndicators: true) {
            VStack(spacing: 24) {
                ForEach(groups) { group in
                    LessonGroupRow(
                        group: group,
                        nextLessonIndex: progress.nextLessonIndex,
                        circlesCompleted: progress.circlesCompleted,
                        debugModeEnabled: progress.debugModeEnabled,
                        onLessonTap: onLessonTap
                    )
                }
            }
            .padding(.vertical, 20)
            .padding(.horizontal, 16)
        }
        .background(Color(.systemGroupedBackground))
    }
}

/// Hero strip height for theme image (same across all week cards).
private let heroPlaceholderHeight: CGFloat = 160

/// Asset catalog name for week theme image (Week1Theme … Week25Theme). Review weeks use placeholder.
private func weekThemeImageName(weekIndex: Int) -> String {
    let n = max(1, min(25, weekIndex + 1))
    return "Week\(n)Theme"
}

struct LessonGroupRow: View {
    let group: LessonGroup
    let nextLessonIndex: Int
    let circlesCompleted: Int
    var debugModeEnabled: Bool = false
    var onLessonTap: (Int) -> Void = { _ in }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Hero: theme color background, week image on top (or studying placeholder for review weeks).
            ZStack {
                group.themeColor
                if group.isReviewWeek {
                    Image(systemName: "book.fill")
                        .font(.system(size: 44))
                        .foregroundStyle(.white.opacity(0.6))
                } else {
                    Image(weekThemeImageName(weekIndex: group.id))
                        .resizable()
                        .scaledToFit()
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
                }
            }
            .frame(height: heroPlaceholderHeight)
            .frame(maxWidth: .infinity)
            .clipped()

            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 8) {
                    Image(systemName: group.imageName)
                        .font(.title2)
                        .foregroundStyle(group.themeColor)
                    Text("Week \(group.id + 1): \(group.name)")
                        .font(.headline)
                        .foregroundStyle(.primary)
                }
                .padding(.horizontal, 4)

                ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(Array(group.lessonIds.enumerated()), id: \.element) { offset, index in
                        let dayInWeek = offset + 1
                        LessonCircleView(
                            lessonIndex: index,
                            dayInWeek: dayInWeek,
                            state: state(for: index),
                            innerColor: group.themeColor,
                            isReviewDay: group.isReviewWeek || dayInWeek == 6 || dayInWeek == 7
                        ) {
                            onLessonTap(index)
                        }
                    }
                }
                .padding(.horizontal, 4)
                }
                .frame(maxWidth: .infinity)
            }
            .padding(16)
        }
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.secondarySystemGroupedBackground))
        )
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
    
    private func state(for index: Int) -> LessonCircleState {
        if index < circlesCompleted { return .completed }
        if index == nextLessonIndex { return .current }
        // In debug mode treat all future circles as tappable (shown as "current").
        if debugModeEnabled { return .current }
        return .upcoming
    }
}

#Preview {
    LessonPathView(
        progress: UserProgress(),
        groups: LessonGroup.allGroups(totalLessons: 21)
    )
}
