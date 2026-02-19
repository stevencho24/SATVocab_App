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
    /// Called once when the user reaches the completion screen (lesson marked complete).
    var onLessonComplete: () -> Void = {}
    @Environment(\.dismiss) private var dismiss

    private let totalQuestions: Int
    @State private var queue: [ExerciseQuestion] = []
    @State private var currentIndex: Int = 0
    @State private var correctCount: Int = 0
    @State private var isComplete: Bool = false
    @State private var completionHopScale: CGFloat = 0.88
    @State private var completionHopOffset: CGFloat = 24

    init(lessonIndex: Int, group: LessonGroup, dayInWeek: Int, onBackToHome: @escaping () -> Void = {}, onLessonComplete: @escaping () -> Void = {}) {
        self.lessonIndex = lessonIndex
        self.group = group
        self.dayInWeek = dayInWeek
        self.onBackToHome = onBackToHome
        self.onLessonComplete = onLessonComplete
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
        .toolbar(.hidden, for: .tabBar)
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
                    let isReview = isReviewQuestion(q)
                    VStack(alignment: .leading, spacing: 0) {
                        if isReview {
                            Text("Reviewing Previous Words!")
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(
                                    RoundedRectangle(cornerRadius: 10)
                                        .fill(group.themeColor)
                                )
                                .padding(.horizontal, 20)
                                .padding(.top, 16)
                                .padding(.bottom, 12)
                        }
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

    /// True if this question's word is in the current day's reviewBatches (vocab_schedule_25_weeks.json).
    private func isReviewQuestion(_ q: ExerciseQuestion) -> Bool {
        guard let word = q.word, !word.isEmpty else { return false }
        let globalDay = group.id * 7 + dayInWeek
        guard let reviewBatches = VocabScheduleLoader.reviewBatches(forDay: globalDay),
              let batchKey = VocabAndTimestampsLoader.batchKey(forWord: word) else { return false }
        return reviewBatches.contains(batchKey)
    }

    private func advanceToNext() {
        currentIndex += 1
        if currentIndex >= queue.count {
            completionHopScale = 0.88
            completionHopOffset = 24
            isComplete = true
            onLessonComplete()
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
        .scaleEffect(completionHopScale)
        .offset(y: completionHopOffset)
        .onAppear {
            withAnimation(.spring(response: 0.45, dampingFraction: 0.7)) {
                completionHopScale = 1.0
                completionHopOffset = 0
            }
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
