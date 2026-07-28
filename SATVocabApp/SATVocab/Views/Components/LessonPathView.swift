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
    var bannerTopic: String = ""
    var bannerDaysToPrize: Int = 0
    var onPrizeTap: () -> Void = {}
    var onLessonTap: (Int) -> Void = { _ in }

    var body: some View {
        ScrollView(.vertical, showsIndicators: true) {
            VStack(spacing: Spacing.l) {
                // The prize banner is the first "card" — same spacing to Week 1 as
                // the gap between any two week cards.
                SoftEdgeTabView(
                    currentWeek: progress.currentWeek,
                    currentTopic: bannerTopic,
                    daysToPrize: bannerDaysToPrize,
                    onPrizeTap: onPrizeTap
                )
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
            // Top gap = the inter-card spacing (banner sits the same distance below
            // the top bar as any two cards sit apart). Fade height matches the top
            // padding so the banner is crisp at rest and melts on scroll.
            .padding(.top, Spacing.l)
            .padding(.bottom, 40)
            .padding(.horizontal, Spacing.base)
        }
        // Gradient fade so cards melt gradually into the page as they scroll under
        // the top bar, instead of hard-cutting off.
        .mask(
            VStack(spacing: 0) {
                LinearGradient(colors: [.clear, .black], startPoint: .top, endPoint: .bottom)
                    .frame(height: Spacing.l)
                Rectangle().fill(.black)
                LinearGradient(colors: [.black, .clear], startPoint: .top, endPoint: .bottom)
                    .frame(height: 36)
            }
        )
        .background(AppColor.pageBackground)
    }
}

/// Uniform hero height. Every week hero is fully saturated (vivid variety per
/// Steven's note); the current week leads by a lift/shadow, not size or opacity.
private let heroHeight: CGFloat = 150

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
            // Hero: pastel theme surface, week image on top (or icon for review
            // weeks). Pastel container per Steven (lighter/Google-style, not dark).
            ZStack {
                group.theme.surface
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
            .frame(height: heroHeight)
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
        // The current week lifts off the page; others sit flat. A moderate radius
        // (not the big .overlay) so the shadow stays inside the horizontal inset
        // and isn't clipped at the scroll edges.
        .shadow(color: isCurrentWeek ? .black.opacity(0.16) : .clear, radius: 8, y: 4)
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
