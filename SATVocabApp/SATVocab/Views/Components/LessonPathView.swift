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
            VStack(spacing: Spacing.l) {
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
            // Top/bottom padding ≥ the fade heights so the first/last card is crisp
            // at rest and only dissolves as it scrolls into the fade zone.
            .padding(.top, 48)
            .padding(.bottom, 44)
            .padding(.horizontal, Spacing.base)
        }
        // A tall gradient fade so cards melt gradually into the page as they scroll
        // up under the banner, instead of hard-cutting off.
        .mask(
            VStack(spacing: 0) {
                LinearGradient(colors: [.clear, .black], startPoint: .top, endPoint: .bottom)
                    .frame(height: 46)
                Rectangle().fill(.black)
                LinearGradient(colors: [.black, .clear], startPoint: .top, endPoint: .bottom)
                    .frame(height: 42)
            }
        )
        .background(AppColor.pageBackground)
    }
}

/// Hero strip heights: the current week gets a taller, saturated hero so it
/// visually leads; other weeks are shorter and lighter (HIER-1 / HIER-7).
private let heroHeightCurrent: CGFloat = 160
private let heroHeightOther: CGFloat = 120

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

    /// The week that contains the next lesson leads the path.
    private var isCurrentWeek: Bool { group.lessonIds.contains(nextLessonIndex) }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Hero: theme background, week image on top (or icon for review weeks).
            ZStack {
                (isCurrentWeek ? group.theme.base : group.theme.light)
                if group.isReviewWeek {
                    HeroIcon(
                        systemName: "book.fill",
                        size: HeroIconSize.sheet,
                        color: group.theme.deep,
                        circleFill: .white.opacity(0.9)
                    )
                } else {
                    Image(weekThemeImageName(weekIndex: group.id))
                        .resizable()
                        .scaledToFit()
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
                }
            }
            .frame(height: isCurrentWeek ? heroHeightCurrent : heroHeightOther)
            .frame(maxWidth: .infinity)
            .clipped()

            VStack(alignment: .leading, spacing: Spacing.m) {
                HStack(spacing: Spacing.s) {
                    Image(systemName: group.imageName)
                        .font(AppFont.headline())
                        .foregroundStyle(AppColor.textSecondary)
                    Text("Week \(group.id + 1): \(group.name)")
                        .font(AppFont.headline())
                        .foregroundStyle(AppColor.textPrimary)
                }

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: Spacing.m) {
                        ForEach(Array(group.lessonIds.enumerated()), id: \.element) { offset, index in
                            let dayInWeek = offset + 1
                            LessonCircleView(
                                lessonIndex: index,
                                dayInWeek: dayInWeek,
                                state: state(for: index),
                                theme: group.theme,
                                isReviewDay: group.isReviewWeek || dayInWeek == 6 || dayInWeek == 7
                            ) {
                                onLessonTap(index)
                            }
                        }
                    }
                    .padding(.horizontal, Spacing.xs)
                    .padding(.vertical, Spacing.xs)
                }
                .frame(maxWidth: .infinity)
                // Fade the trailing edge so off-screen days 5–7 are discoverable.
                .mask(
                    LinearGradient(
                        stops: [
                            .init(color: .black, location: 0),
                            .init(color: .black, location: 0.9),
                            .init(color: .clear, location: 1)
                        ],
                        startPoint: .leading, endPoint: .trailing
                    )
                )
            }
            .padding(Spacing.base)
        }
        .background(AppColor.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: Radius.card, style: .continuous))
        .elevation(isCurrentWeek ? .raised : nil)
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
