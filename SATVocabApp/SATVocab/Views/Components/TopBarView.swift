//
//  TopBarView.swift
//  SAT Vocab App
//
//  # weeks / 25 weeks (graduation cap) | words mastered (10 per lesson that has new words / audio) | streak N / 7 (flame).
//

import SwiftUI

struct TopBarView: View {
    @ObservedObject var progress: UserProgress
    
    var body: some View {
        HStack {
            Spacer(minLength: 0)
            HStack(spacing: Spacing.base) {
                // # weeks / 25 weeks
                StatBadge(
                    systemImage: "graduationcap.fill",
                    value: "\(progress.currentWeek) / \(UserProgress.totalWeeks) weeks"
                )
                // words mastered (10 per lesson with new words only)
                StatBadge(
                    systemImage: "text.book.closed.fill",
                    value: "\(progress.wordsMastered) words"
                )
                // streak N / 7 — the motivator, so it gets the one accent (HIER-7)
                StatBadge(
                    systemImage: "flame.fill",
                    value: "\(progress.streakCount) / 7",
                    tint: AppColor.streak,
                    emphasized: true
                )
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, Spacing.base)
        .padding(.vertical, Spacing.m)
        .background(AppColor.barBackground)
    }
}

#Preview {
    TopBarView(progress: UserProgress())
        .previewLayout(.sizeThatFits)
}
