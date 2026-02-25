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
            HStack(spacing: 16) {
                // # weeks / 25 weeks (graduation cap)
                HStack(spacing: 4) {
                    Image(systemName: "graduationcap.fill")
                        .font(.system(size: 18))
                        .foregroundStyle(.primary)
                    Text("\(progress.currentWeek) / \(UserProgress.totalWeeks) weeks")
                        .font(.subheadline.weight(.medium))
                }
                
                Text("|")
                    .foregroundStyle(.secondary)
                
                // words mastered (10 per lesson with new words only)
                HStack(spacing: 4) {
                    Image(systemName: "text.book.closed.fill")
                        .font(.system(size: 18))
                        .foregroundStyle(.blue)
                    Text("\(progress.wordsMastered) words")
                        .font(.subheadline.weight(.medium))
                }
                
                Text("|")
                    .foregroundStyle(.secondary)
                
                // streak N / 7 (flame)
                HStack(spacing: 4) {
                    Image(systemName: "flame.fill")
                        .font(.system(size: 18))
                        .foregroundStyle(.orange)
                    Text("\(progress.streakCount) / 7")
                        .font(.subheadline.weight(.medium))
                }
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(Color(.systemBackground))
    }
}

#Preview {
    TopBarView(progress: UserProgress())
        .previewLayout(.sizeThatFits)
}
