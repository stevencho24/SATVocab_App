//
//  ExerciseView.swift
//  SAT Vocab App
//
//  One question at a time; progress bar (correct/total); wrong questions re-added to end with shuffled choices.
//  Week 1 only (Day 1–7); other weeks show "Coming soon".
//

import SwiftUI

struct ExerciseView: View {
    let lessonIndex: Int
    let group: LessonGroup
    let dayInWeek: Int
    var onBackToHome: () -> Void = {}
    @Environment(\.dismiss) private var dismiss

    private let totalQuestions: Int
    @State private var queue: [ExerciseQuestion] = []
    @State private var currentIndex: Int = 0
    @State private var correctCount: Int = 0
    @State private var isComplete: Bool = false

    init(lessonIndex: Int, group: LessonGroup, dayInWeek: Int, onBackToHome: @escaping () -> Void = {}) {
        self.lessonIndex = lessonIndex
        self.group = group
        self.dayInWeek = dayInWeek
        self.onBackToHome = onBackToHome
        let set = ExerciseLoader.load(groupIndex: group.id, dayInWeek: dayInWeek)
        self.totalQuestions = set?.questions.count ?? 0
        self._queue = State(initialValue: set?.questions ?? [])
    }

    var body: some View {
        Group {
            if totalQuestions == 0 {
                comingSoonView
            } else if isComplete {
                completionView
            } else if currentIndex < queue.count {
                questionView
            } else {
                completionView
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Exercises")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var comingSoonView: some View {
        VStack(spacing: 16) {
            Text("Coming soon")
                .font(.title2.weight(.semibold))
                .foregroundStyle(.secondary)
            Text("Week \(group.id + 1): \(group.name) — Day \(dayInWeek)")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
    }

    private var questionView: some View {
        VStack(spacing: 0) {
            progressBar

            ScrollView {
                if currentIndex < queue.count {
                    let q = queue[currentIndex]
                    MultipleChoiceQuestionView(
                        question: q.question,
                        choices: q.choices,
                        correctIndex: q.correctIndex,
                        definition: q.definition,
                        word: q.word,
                        themeColor: group.themeColor,
                        onAnswer: { correct in
                            if correct {
                                correctCount += 1
                            } else {
                                queue.append(q.shuffled())
                            }
                            advanceToNext()
                        }
                    )
                }
            }
        }
    }

    private var progressBar: some View {
        let total = totalQuestions
        let progress = total > 0 ? CGFloat(correctCount) / CGFloat(total) : 0
        return VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text("\(correctCount) / \(total) correct")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.secondary)
                Spacer()
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color(.tertiarySystemFill))
                        .frame(height: 8)
                    RoundedRectangle(cornerRadius: 4)
                        .fill(group.themeColor)
                        .frame(width: max(0, geo.size.width * progress), height: 8)
                }
            }
            .frame(height: 8)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
        .background(Color(.secondarySystemGroupedBackground))
    }

    private func advanceToNext() {
        currentIndex += 1
        if currentIndex >= queue.count {
            isComplete = true
        }
    }

    private var completionView: some View {
        VStack(spacing: 24) {
            Spacer()
            Image(systemName: "star.fill")
                .font(.system(size: 56))
                .foregroundStyle(group.themeColor)
            Text("You did it!")
                .font(.largeTitle.weight(.bold))
                .foregroundStyle(.primary)
            Text("\(correctCount) out of \(totalQuestions) correct — way to go!")
                .font(.title3)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            Text("Keep it up! 🎉")
                .font(.headline)
                .foregroundStyle(group.themeColor)
            Spacer()
            Button {
                onBackToHome()
            } label: {
                Text("Back to home")
                    .font(.headline)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(
                        RoundedRectangle(cornerRadius: 14)
                            .fill(group.themeColor)
                    )
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 32)
        }
    }
}

#Preview {
    NavigationStack {
        ExerciseView(
            lessonIndex: 0,
            group: LessonGroup.allGroups(totalLessons: 175)[0],
            dayInWeek: 1
        )
    }
}
