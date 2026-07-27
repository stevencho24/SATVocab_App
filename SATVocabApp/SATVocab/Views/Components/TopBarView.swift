//
//  TopBarView.swift
//  SAT Vocab App
//
//  # weeks / 25 weeks (graduation cap) | words mastered (10 per lesson that has new words / audio) | streak N / 7 (flame).
//

import SwiftUI

struct TopBarView: View {
    @ObservedObject var progress: UserProgress

    /// Which stat's detail sheet is open.
    private enum StatSheet: Int, Identifiable { case topics, words, milestones, streak; var id: Int { rawValue } }
    @State private var activeSheet: StatSheet?

    /// The current week's theme color, for the study-level (weeks) icon.
    private var currentWeekColor: Color {
        WeekTheme.forWeek(max(0, progress.currentWeek - 1)).base
    }

    /// Semi-branded fill for the words icon — the app's own theme hues (variety of
    /// vocabulary), not a loud full rainbow.
    static let wordsGradient = LinearGradient(
        colors: [WeekTheme.green.base, WeekTheme.blue.base, WeekTheme.purple.base],
        startPoint: .topLeading, endPoint: .bottomTrailing
    )

    var body: some View {
        HStack(spacing: 0) {
            // weeks (study level) → topic ladder. Cap tinted the current week's color.
            StatBadge(
                systemImage: "graduationcap.fill",
                value: "\(progress.currentWeek) / \(UserProgress.totalWeeks)",
                tint: currentWeekColor
            ) { activeSheet = .topics }

            Spacer(minLength: Spacing.s)

            // words → words learned. Semi-branded gradient = the variety of vocab.
            StatBadge(
                systemImage: "text.book.closed.fill",
                value: "\(progress.wordsMastered)",
                iconStyle: AnyShapeStyle(Self.wordsGradient)
            ) { activeSheet = .words }

            Spacer(minLength: Spacing.s)

            // milestones → the achievement ladder toward 1,000 words.
            StatBadge(
                systemImage: "trophy.fill",
                value: "\(MilestonesView.reachedCount(words: progress.wordsMastered))",
                tint: Palette.yellow600
            ) { activeSheet = .milestones }

            Spacer(minLength: Spacing.s)

            // fire streak (uncapped) → streak calendar. Lights up once a streak is
            // going; a red dot warns when today's lesson isn't done yet.
            StatBadge(
                systemImage: "flame.fill",
                value: "\(progress.currentStreak)",
                tint: progress.currentStreak > 0 ? AppColor.streak : AppColor.textTertiary,
                emphasized: progress.currentStreak > 0,
                warning: !progress.completedToday
            ) { activeSheet = .streak }
        }
        // Row inset = the card inset, so the outer two badges align with the card edges.
        .padding(.horizontal, Spacing.base)
        .padding(.vertical, Spacing.s)
        .background(AppColor.pageBackground)
        .sheet(item: $activeSheet) { sheet in
            switch sheet {
            case .topics: TopicLadderView(progress: progress)
            case .words: WordsMasteredView(progress: progress)
            case .milestones: MilestonesView(progress: progress)
            case .streak: StreakCalendarSheet(progress: progress)
            }
        }
    }
}

#Preview {
    TopBarView(progress: UserProgress())
        .previewLayout(.sizeThatFits)
}
