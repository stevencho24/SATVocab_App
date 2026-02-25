//
//  AudioLessonView.swift
//  SAT Vocab App
//
//  Now Playing–style audio lesson: theme-colored image, title, day's words (2×5) with timestamp
//  highlight/seek, waveform, playback controls. Pauses when leaving (to exercises or home); keeps playing when app backgrounds.
//  Now Playing info (lock/background): lesson title and week theme image (non–review weeks only).
//

import SwiftUI
import MediaPlayer

/// Asset catalog names for the 25 weekly theme images. Add images with these names to show per-week art.
private func weekThemeImageName(weekIndex: Int) -> String {
    let n = max(1, min(25, weekIndex + 1))
    return "Week\(n)Theme"
}

private func formatTime(_ t: TimeInterval) -> String {
    let m = Int(t) / 60
    let s = Int(t) % 60
    return String(format: "%d:%02d", m, s)
}

struct AudioLessonView: View {
    let lessonIndex: Int
    let group: LessonGroup
    let dayInWeek: Int
    var onComplete: () -> Void = {}
    var onBackToHome: () -> Void = {}
    /// Called when the user reaches the exercise completion screen (lesson marked complete).
    var onLessonComplete: () -> Void = {}
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var progress: UserProgress

    /// Day # for JSON and future audio naming (1–5, 8–12, …). Only 1–5 have audio/vocab; this view is not shown for 6–7.
    private var dayNumber: Int { group.id * 7 + dayInWeek }

    @StateObject private var audio: AudioPlaybackController
    private let wordsWithTimestamps: [WordWithTimestamp]
    @State private var hasCompletedPlaybackOnce = false
    @State private var showExerciseView = false
    @State private var toExercisesButtonScale: CGFloat = 0.6
    @State private var toExercisesHighlightOpacity: Double = 1.0
    @State private var showLeaveExerciseWarning = false

    init(lessonIndex: Int, group: LessonGroup, dayInWeek: Int, onComplete: @escaping () -> Void = {}, onBackToHome: @escaping () -> Void = {}, onLessonComplete: @escaping () -> Void = {}) {
        self.lessonIndex = lessonIndex
        self.group = group
        self.dayInWeek = dayInWeek
        self.onComplete = onComplete
        self.onBackToHome = onBackToHome
        self.onLessonComplete = onLessonComplete
        let dayNum = group.id * 7 + dayInWeek
        _audio = StateObject(wrappedValue: AudioPlaybackController(dayNumber: dayNum))
        wordsWithTimestamps = VocabAndTimestampsLoader.wordsWithTimestamps(groupIndex: group.id, dayInWeek: dayInWeek)
    }

    private let horizontalPadding: CGFloat = 20
    private let waveformSideMargin: CGFloat = 16
    private let coverCornerRadius: CGFloat = 12

    var body: some View {
        GeometryReader { geo in
            let maxCoverWidth = geo.size.width - 2 * horizontalPadding
            VStack(spacing: 0) {
                // Cover: takes all remaining vertical space; square, capped by width (dynamic for device)
                GeometryReader { coverGeo in
                    let allocatedHeight = max(coverGeo.size.height, 100)
                    let side = min(allocatedHeight, maxCoverWidth)
                    ZStack {
                        group.themeColor
                        if group.isReviewWeek {
                            Image(systemName: "book.fill")
                                .font(.system(size: 36))
                                .foregroundStyle(.white.opacity(0.6))
                        } else {
                            Image(weekThemeImageName(weekIndex: group.id))
                                .resizable()
                                .scaledToFit()
                                .frame(width: side, height: side, alignment: .bottom)
                        }
                    }
                    .frame(width: side, height: side)
                    .clipShape(RoundedRectangle(cornerRadius: coverCornerRadius))
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
                .frame(maxHeight: .infinity)

                VStack(alignment: .leading, spacing: 8) {
                    Text(titleText)
                        .font(.title3.weight(.bold))
                        .foregroundStyle(.primary)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)

                    // Word buttons above "SAT Vocab" (theme-colored highlight); all active after first completion
                    wordButtonsGrid(currentTime: audio.currentTime, hasCompletedOnce: hasCompletedPlaybackOnce)

                    Text("SAT Vocab")
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    // Waveform (filled by progress), full width with side margin, fixed height
                    let progress = audio.duration > 0 ? audio.currentTime / audio.duration : 0
                    let waveformSpacing: CGFloat = 2
                    let barCount = 40
                    let waveformWidth = max(0, geo.size.width - 2 * horizontalPadding - 2 * waveformSideMargin)
                    let barWidth = waveformWidth > 0 ? max(2, (waveformWidth - waveformSpacing * CGFloat(barCount - 1)) / CGFloat(barCount)) : 2
                    HStack(spacing: waveformSpacing) {
                        ForEach(0..<barCount, id: \.self) { i in
                            RoundedRectangle(cornerRadius: 1)
                                .fill(i < Int(progress * Double(barCount)) ? Color.primary.opacity(0.6) : Color.primary.opacity(0.2))
                                .frame(width: barWidth, height: CGFloat([18, 24, 20, 28, 14, 26, 18, 22, 28, 16][i % 10]))
                        }
                    }
                    .frame(width: waveformWidth, height: 28)
                    .frame(maxWidth: .infinity)

                    HStack {
                        Text(formatTime(audio.currentTime))
                            .font(.caption2.monospacedDigit())
                            .foregroundStyle(.secondary)
                        Spacer()
                        Text(formatTime(audio.duration))
                            .font(.caption2.monospacedDigit())
                            .foregroundStyle(.secondary)
                    }

                    // Playback controls (compact)
                    HStack(spacing: 32) {
                        Button { audio.skipBackward() } label: {
                            Image(systemName: "backward.fill")
                                .font(.title3)
                        }
                        .foregroundStyle(.primary)

                        Button { audio.togglePlayPause() } label: {
                            Image(systemName: audio.isPlaying ? "pause.fill" : "play.fill")
                                .font(.system(size: 36))
                                .frame(width: 64, height: 64)
                                .background(Circle().fill(Color.primary.opacity(0.15)))
                        }
                        .foregroundStyle(.primary)

                        Button { audio.skipForward() } label: {
                            Image(systemName: "forward.fill")
                                .font(.title3)
                        }
                        .foregroundStyle(.primary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                }
                .padding(.horizontal, 20)
                .padding(.top, 12)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Audio Lesson")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .tabBar)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button {
                    if lessonIndex == progress.nextLessonIndex, progress.hasInProgressExerciseForCurrentLesson {
                        showLeaveExerciseWarning = true
                    } else {
                        onBackToHome()
                    }
                } label: {
                    Image(systemName: "chevron.left")
                }
            }
            ToolbarItem(placement: .topBarTrailing) {
                if hasCompletedPlaybackOnce {
                    Button("To Exercises!") {
                        showExerciseView = true
                    }
                    .foregroundStyle(.primary)
                    .scaleEffect(toExercisesButtonScale)
                    .overlay {
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(group.themeColor, lineWidth: 2)
                            .opacity(toExercisesHighlightOpacity)
                            .padding(-4)
                    }
                }
            }
        }
        .alert("Are you sure? Exercise progress will be lost!", isPresented: $showLeaveExerciseWarning) {
            Button("Cancel", role: .cancel) { }
            Button("Leave", role: .destructive) {
                progress.clearInProgressExercise()
                onBackToHome()
            }
        } message: {
            Text("You have incomplete exercises for this lesson. Leaving will reset your progress.")
        }
        .onAppear {
            progress.setCurrentLessonContext(lessonIndex: lessonIndex, screen: .audio)
            if progress.hasCompletedAudio(lessonIndex: lessonIndex) {
                hasCompletedPlaybackOnce = true
                toExercisesButtonScale = 1.0
                toExercisesHighlightOpacity = 0
            }
            if !hasCompletedPlaybackOnce, let saved = progress.loadLastAudioTimestamp(lessonIndex: lessonIndex) {
                audio.seek(to: saved)
                audio.pause()
            }
            updateNowPlayingInfo()
        }
        .onDisappear {
            progress.clearCurrentLessonContext()
            audio.pause()
            if !hasCompletedPlaybackOnce {
                let lastWordTime = lastWordBoundaryPassed(audio.currentTime)
                progress.saveLastAudioTimestamp(lessonIndex: lessonIndex, time: lastWordTime)
            }
        }
        .onChange(of: audio.didReachEnd) { _, reached in
            if reached {
                hasCompletedPlaybackOnce = true
                progress.markAudioCompleted(lessonIndex: lessonIndex)
                toExercisesButtonScale = 0.6
                toExercisesHighlightOpacity = 1.0
                withAnimation(.spring(response: 0.35, dampingFraction: 0.6)) {
                    toExercisesButtonScale = 1.15
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                    withAnimation(.easeOut(duration: 0.2)) {
                        toExercisesButtonScale = 1.0
                    }
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
                    withAnimation(.easeOut(duration: 0.4)) {
                        toExercisesHighlightOpacity = 0
                    }
                }
            }
        }
        .background {
            NavigationLink(
                destination: ExerciseView(lessonIndex: lessonIndex, group: group, dayInWeek: dayInWeek, onBackToHome: onBackToHome, onLessonComplete: onLessonComplete),
                isActive: $showExerciseView
            ) {
                EmptyView()
            }
        }
    }

    /// Current word index: last word whose timestamp <= currentTime. -1 if none.
    private func currentWordIndex(currentTime: TimeInterval) -> Int {
        wordsWithTimestamps.lastIndex(where: { $0.timestamp <= currentTime }) ?? -1
    }

    @ViewBuilder
    private func wordButtonsGrid(currentTime: TimeInterval, hasCompletedOnce: Bool) -> some View {
        let current = currentWordIndex(currentTime: currentTime)
        let columns = [GridItem(.flexible()), GridItem(.flexible())]
        LazyVGrid(columns: columns, spacing: 6) {
            ForEach(Array(wordsWithTimestamps.enumerated()), id: \.element.id) { index, item in
                let reached = (currentTime >= item.timestamp) || hasCompletedOnce
                let isCurrent = index == current
                Button {
                    if reached { audio.seek(to: item.timestamp) }
                } label: {
                    Text(item.word)
                        .font(.subheadline.weight(isCurrent ? .bold : .medium))
                        .foregroundStyle(reached ? (isCurrent ? group.themeColor : Color.primary) : Color.secondary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                        .padding(.horizontal, 10)
                        .background(
                            RoundedRectangle(cornerRadius: 6)
                                .fill(isCurrent ? group.themeColor.opacity(0.45) : (reached ? group.themeColor.opacity(0.2) : group.themeColor.opacity(0.1)))
                        )
                }
                .buttonStyle(.plain)
                .disabled(!reached)
            }
        }
    }

    private var titleText: String {
        "Week \(group.id + 1): \(group.name) Day \(dayInWeek)"
    }

    /// Last word boundary (timestamp) that currentTime has passed. Used to persist resume position before first full listen.
    private func lastWordBoundaryPassed(_ currentTime: TimeInterval) -> TimeInterval {
        let passed = wordsWithTimestamps.filter { $0.timestamp <= currentTime }
        return passed.last?.timestamp ?? 0
    }

    /// Set lock screen / Now Playing: title = lesson title; artwork = week theme image (non–review weeks only).
    private func updateNowPlayingInfo() {
        var nowPlaying = [String: Any]()
        nowPlaying[MPMediaItemPropertyTitle] = titleText
        if !group.isReviewWeek, let image = UIImage(named: weekThemeImageName(weekIndex: group.id)) {
            nowPlaying[MPMediaItemPropertyArtwork] = MPMediaItemArtwork(image: image)
        }
        MPNowPlayingInfoCenter.default().nowPlayingInfo = nowPlaying.isEmpty ? nil : nowPlaying
    }
}

#Preview {
    NavigationStack {
        AudioLessonView(
            lessonIndex: 0,
            group: LessonGroup.allGroups(totalLessons: 175)[0],
            dayInWeek: 1
        )
        .environmentObject(UserProgress())
    }
}
