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
    private enum StatSheet: Int, Identifiable { case topics, words, streak; var id: Int { rawValue } }
    @State private var activeSheet: StatSheet?

    var body: some View {
        HStack {
            Spacer(minLength: 0)
            HStack(spacing: Spacing.s) {
                // weeks → topic progression ladder (cap icon implies "weeks")
                StatBadge(
                    systemImage: "graduationcap.fill",
                    value: "\(progress.currentWeek) / \(UserProgress.totalWeeks)"
                ) { activeSheet = .topics }
                // words → words learned (book icon implies "words")
                StatBadge(
                    systemImage: "text.book.closed.fill",
                    value: "\(progress.wordsMastered)"
                ) { activeSheet = .words }
                // fire streak (uncapped) → streak calendar. The motivator gets the accent
                // (HIER-7) — but the flame only "lights up" once a streak is going.
                StatBadge(
                    systemImage: "flame.fill",
                    value: "\(progress.currentStreak)",
                    tint: progress.currentStreak > 0 ? AppColor.streak : AppColor.textTertiary,
                    emphasized: progress.currentStreak > 0
                ) { activeSheet = .streak }
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, Spacing.base)
        .padding(.vertical, Spacing.xs)
        .background(AppColor.barBackground)
        .sheet(item: $activeSheet) { sheet in
            switch sheet {
            case .topics: TopicLadderView(progress: progress)
            case .words: WordsMasteredView(progress: progress)
            case .streak: StreakCalendarSheet(progress: progress)
            }
        }
    }
}

#Preview {
    TopBarView(progress: UserProgress())
        .previewLayout(.sizeThatFits)
}
