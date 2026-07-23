//
//  ExerciseView.swift
//  SAT Vocab App
//
//  One question at a time; progress bar (correct/total); wrong questions re-added to end with shuffled choices.
//  Loads `Day{N}_exercises.json` for the global day (shows "Coming soon" only if the file is missing).
//

import SwiftUI
import AVFoundation

struct ExerciseView: View {
    let lessonIndex: Int
    let group: LessonGroup
    let dayInWeek: Int
    var onBackToHome: () -> Void = {}
    /// Called once when the user reaches the completion screen (lesson marked complete).
    var onLessonComplete: () -> Void = {}
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var progress: UserProgress

    private let totalQuestions: Int
    @State private var queue: [ExerciseQuestion] = []
    @State private var currentIndex: Int = 0
    @State private var correctCount: Int = 0
    @State private var isComplete: Bool = false
    @State private var hasRestoredFromPersistence = false
    @State private var completionHopScale: CGFloat = 0.88
    @State private var completionHopOffset: CGFloat = 24
    @State private var completionFanfarePlayer: AVAudioPlayer?
    @State private var showShareSheet = false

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
        .onAppear {
            progress.setCurrentLessonContext(lessonIndex: lessonIndex, screen: .exercise)
            guard !hasRestoredFromPersistence, lessonIndex == progress.nextLessonIndex,
                  let state = progress.loadInProgressExercise(lessonIndex: lessonIndex) else { return }
            queue = state.queue
            currentIndex = state.currentIndex
            correctCount = state.correctCount
            isComplete = (state.currentIndex >= state.queue.count)
            hasRestoredFromPersistence = true
        }
        .onDisappear {
            progress.clearCurrentLessonContext()
            persistIfCurrentLesson()
        }
    }

    /// Persist in-progress state only for the current lesson when at least one question was answered and not complete.
    private func persistIfCurrentLesson() {
        guard lessonIndex == progress.nextLessonIndex, !isComplete else { return }
        let hasStarted = currentIndex > 0 || correctCount > 0
        guard hasStarted, currentIndex < queue.count || !queue.isEmpty else { return }
        progress.saveInProgressExercise(lessonIndex: lessonIndex, currentIndex: currentIndex, correctCount: correctCount, totalQuestions: totalQuestions, queue: queue)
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
                            Text(reviewHeaderText(for: q))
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

                        Text("Feel free to go back to the audio lesson and relisten unsure words!")
                            .font(.subheadline)
                            .foregroundStyle(.white)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 12)
                            .frame(maxWidth: .infinity)
                            .background(
                                ZStack {
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(group.themeColor)
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(.white.opacity(0.2))
                                }
                            )
                            .padding(.horizontal, 20)
                            .padding(.top, 20)
                            .padding(.bottom, 16)
                    }
                }
            }
        }
    }

    private var progressBar: some View {
        let total = totalQuestions
        let progressValue = total > 0 ? CGFloat(correctCount) / CGFloat(total) : 0
        return VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text("\(correctCount) / \(total) correct")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.secondary)
                Spacer()
            }
            Text("Week \(group.id + 1): \(group.name) Day \(dayInWeek)")
                .font(.caption)
                .foregroundStyle(.secondary)
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color(.tertiarySystemFill))
                        .frame(height: 8)
                    RoundedRectangle(cornerRadius: 4)
                        .fill(group.themeColor)
                        .frame(width: max(0, geo.size.width * progressValue), height: 8)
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

    /// "Reviewing Week X, Day Y" from the question word's batch key (e.g. "Day 12" → Week 2, Day 5). Fallback: "Reviewing previous words."
    private func reviewHeaderText(for q: ExerciseQuestion) -> String {
        guard let word = q.word, !word.isEmpty,
              let batchKey = VocabAndTimestampsLoader.batchKey(forWord: word) else {
            return "Reviewing previous words."
        }
        // batchKey is "Day N" (N = global 1-based day)
        let prefix = "Day "
        guard batchKey.hasPrefix(prefix), let globalDay = Int(batchKey.dropFirst(prefix.count)) else {
            return "Reviewing previous words."
        }
        let week = (globalDay - 1) / 7 + 1
        let dayInWeekOrigin = (globalDay - 1) % 7 + 1
        return "Reviewing Week \(week), Day \(dayInWeekOrigin)"
    }

    private func advanceToNext() {
        currentIndex += 1
        if currentIndex >= queue.count {
            completionHopScale = 0.88
            completionHopOffset = 24
            isComplete = true
            if lessonIndex == progress.nextLessonIndex {
                progress.clearInProgressExercise()
                onLessonComplete()
            }
        } else {
            persistIfCurrentLesson()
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
                showShareSheet = true
            } label: {
                Label("Share your win", systemImage: "square.and.arrow.up")
                    .font(.headline)
                    .foregroundStyle(group.themeColor)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(
                        RoundedRectangle(cornerRadius: 14)
                            .strokeBorder(group.themeColor, lineWidth: 1.5)
                    )
            }
            .padding(.horizontal, 24)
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
        .sheet(isPresented: $showShareSheet) {
            ShareCardSheet(
                group: group,
                dayNumber: lessonIndex + 1,
                correctCount: correctCount,
                totalQuestions: totalQuestions,
                streakCount: progress.streakCount,
                wordsMastered: progress.wordsMastered
            )
        }
        .onAppear {
            withAnimation(.spring(response: 0.45, dampingFraction: 0.7)) {
                completionHopScale = 1.0
                completionHopOffset = 0
            }
            playCompletionFanfare()
        }
    }

    /// Plays the lesson-completion fanfare once when the completion view appears. Requires "Fanfare Sound Effects (mp3cut.net).mp3" in the app bundle. Volume set to 0.5.
    private func playCompletionFanfare() {
        guard let url = Bundle.main.url(forResource: "Fanfare Sound Effects (mp3cut.net)", withExtension: "mp3") else { return }
        do {
            try AVAudioSession.sharedInstance().setCategory(.ambient, mode: .default)
            let player = try AVAudioPlayer(contentsOf: url)
            completionFanfarePlayer = player
            player.volume = 0.1
            player.prepareToPlay()
            player.play()
        } catch { }
    }
}

#Preview {
    NavigationStack {
        ExerciseView(
            lessonIndex: 0,
            group: LessonGroup.allGroups(totalLessons: 175)[0],
            dayInWeek: 1
        )
        .environmentObject(UserProgress())
    }
}
