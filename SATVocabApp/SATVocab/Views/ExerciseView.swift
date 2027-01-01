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
    /// The story format the student just listened to, so quiz scores can be compared by format.
    var storyFormat: StoryFormat = .short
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
    /// When the exercises screen opened this visit, for `exercise_completed` timing.
    @State private var openedAt = Date()
    @State private var completionHopScale: CGFloat = 0.88
    @State private var completionHopOffset: CGFloat = 24
    @State private var completionFanfarePlayer: AVAudioPlayer?
    @State private var showShareSheet = false

    init(lessonIndex: Int, group: LessonGroup, dayInWeek: Int, storyFormat: StoryFormat = .short, onBackToHome: @escaping () -> Void = {}, onLessonComplete: @escaping () -> Void = {}) {
        self.storyFormat = storyFormat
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
        .background(AppColor.pageBackground)
        .navigationTitle("Exercises")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.hidden, for: .tabBar)
        .onAppear {
            progress.setCurrentLessonContext(lessonIndex: lessonIndex, screen: .exercise)
            openedAt = Date()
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
        EmptyState(
            title: "Coming soon",
            systemImage: "hourglass",
            message: "Week \(group.id + 1): \(group.name), Day \(dayInWeek)"
        )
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
                            Banner(tint: group.theme.tint, textColor: group.theme.deep) {
                                Text(reviewHeaderText(for: q))
                                    .font(AppFont.footnote(.semibold))
                                    .frame(maxWidth: .infinity)
                            }
                            .padding(.horizontal, Spacing.base)
                            .padding(.top, Spacing.base)
                            .padding(.bottom, Spacing.m)
                        }
                        MultipleChoiceQuestionView(
                            question: q.question,
                            choices: q.choices,
                            correctIndex: q.correctIndex,
                            definition: q.definition,
                            word: q.word,
                            theme: group.theme,
                            onAnswer: { correct in
                                if correct {
                                    correctCount += 1
                                } else {
                                    queue.append(q.shuffled())
                                }
                                advanceToNext()
                            }
                        )

                        Banner(tint: group.theme.tint, textColor: group.theme.deep) {
                            Text("Feel free to go back to the audio lesson and relisten unsure words!")
                                .font(AppFont.footnote())
                                .multilineTextAlignment(.center)
                                .frame(maxWidth: .infinity)
                        }
                        .padding(.horizontal, Spacing.base)
                        .padding(.top, Spacing.l)
                        .padding(.bottom, Spacing.base)
                    }
                }
            }
        }
    }

    private var progressBar: some View {
        let total = totalQuestions
        // Bar fraction = unique correct / total unique questions. This is already
        // monotonic (correctCount only increments, denominator is fixed) and reaches
        // 1.0 at completion, so it never runs backward even as wrong answers re-queue.
        let progressValue = total > 0 ? CGFloat(correctCount) / CGFloat(total) : 0
        return VStack(alignment: .leading, spacing: Spacing.s) {
            HStack {
                Text("\(correctCount) / \(total) correct")
                    .font(AppFont.footnote(.medium))
                    .foregroundStyle(AppColor.textSecondary)
                Spacer()
            }
            Text("Week \(group.id + 1): \(group.name) Day \(dayInWeek)")
                .font(AppFont.caption())
                .foregroundStyle(AppColor.textSecondary)
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: Radius.chip / 2)
                        .fill(AppColor.fill)
                        .frame(height: 8)
                    RoundedRectangle(cornerRadius: Radius.chip / 2)
                        .fill(group.theme.base)
                        .frame(width: max(0, geo.size.width * progressValue), height: 8)
                }
            }
            .frame(height: 8)
        }
        .padding(.horizontal, Spacing.base)
        .padding(.vertical, Spacing.m)
        .background(AppColor.cardBackground)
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
            Analytics.capture("exercise_completed",
                              Analytics.LessonContext(week: group.id + 1, day: dayInWeek, lessonIndex: lessonIndex, format: storyFormat.rawValue),
                              ["total_questions": totalQuestions,
                               // Each wrong answer re-queues the question, so extra queue items = wrong answers.
                               "wrong_answers": max(0, queue.count - totalQuestions),
                               "is_current_lesson": lessonIndex == progress.nextLessonIndex,
                               // Time on the exercises screen this visit. If the student left
                               // mid-quiz and came back, `resumed` is true and this covers
                               // only the last sitting.
                               "duration_seconds": Int(Date().timeIntervalSince(openedAt).rounded()),
                               "resumed": hasRestoredFromPersistence])
            if lessonIndex == progress.nextLessonIndex {
                progress.clearInProgressExercise()
                onLessonComplete()
            }
        } else {
            persistIfCurrentLesson()
        }
    }

    /// The celebration stack: the lesson card, followed by a streak-milestone card
    /// when this completion lands on a 7-day multiple (Steven A2 — back-to-back with
    /// a "Next" control between them).
    private var celebrationQueue: [Achievement] {
        var queue: [Achievement] = [
            .lessonComplete(group: group, dayNumber: lessonIndex + 1, streakCount: progress.streakCount)
        ]
        if progress.currentStreak > 0, progress.currentStreak % 7 == 0 {
            queue.append(.streakMilestone(days: progress.currentStreak))
        }
        return queue
    }

    private var completionView: some View {
        VStack(spacing: Spacing.l) {
            Spacer()
            HeroIcon(systemName: "star.fill",
                     size: HeroIconSize.screen,
                     color: group.theme.deep,
                     circleFill: group.theme.tint)
            Text("You did it!")
                .font(AppFont.display())
                .foregroundStyle(AppColor.textPrimary)
            Text("\(correctCount) out of \(totalQuestions) correct. Way to go!")
                .font(AppFont.title(.regular))
                .foregroundStyle(AppColor.textSecondary)
                .multilineTextAlignment(.center)
            Text("Keep it up! 🎉")
                .font(AppFont.headline())
                .foregroundStyle(AppColor.textSecondary)
            Spacer()
            Button {
                onBackToHome()
            } label: {
                Text("Back to home")
            }
            .buttonStyle(PrimaryButtonStyle(fill: group.theme.base))
            .padding(.horizontal, Spacing.l)
            Button {
                showShareSheet = true
            } label: {
                Label("Share your win", systemImage: "square.and.arrow.up")
            }
            .buttonStyle(SecondaryButtonStyle(tint: group.theme.tint, textColor: group.theme.deep))
            .padding(.horizontal, Spacing.l)
            .padding(.bottom, Spacing.xl)
        }
        .scaleEffect(completionHopScale)
        .offset(y: completionHopOffset)
        .fullScreenCover(isPresented: $showShareSheet) {
            AchievementCelebrationView(achievements: celebrationQueue)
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
