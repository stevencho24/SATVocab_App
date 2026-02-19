//
//  ReviewDayView.swift
//  SAT Vocab App
//
//  Shown for day 6 and 7 of each week (N×7−1, N×7) and for all days in Review weeks (5, 10, 15, 20, 25).
//  No audio lesson; user goes directly to exercises.
//

import SwiftUI

struct ReviewDayView: View {
    let group: LessonGroup
    let dayInWeek: Int
    var onContinueToExercises: () -> Void = {}
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 24) {
            Text("Review Day")
                .font(.title.weight(.bold))
                .foregroundStyle(.primary)
            Text("No audio lesson today. Continue to exercises.")
                .font(.body)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            Button("Continue to exercises") {
                onContinueToExercises()
                dismiss()
            }
            .buttonStyle(.borderedProminent)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Week \(group.id + 1): \(group.name) Day \(dayInWeek)")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Done") {
                    dismiss()
                }
                .foregroundStyle(.primary)
            }
        }
    }
}
