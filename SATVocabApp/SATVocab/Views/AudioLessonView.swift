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
    @State private var wordsWithTimestamps: [WordWithTimestamp]
    /// Story mode (weeks 18–19). `showsFormatPicker` stays false for every other lesson.
    @State private var format: StoryFormat = .short
    @State private var showsFormatPicker = false
    @State private var showStoryIntro = false
    @State private var hasCompletedPlaybackOnce = false
    @State private var showExerciseView = false
    @State private var showLeaveExerciseWarning = false
    @State private var showSpeedOptions = false

    init(lessonIndex: Int, group: LessonGroup, dayInWeek: Int, onComplete: @escaping () -> Void = {}, onBackToHome: @escaping () -> Void = {}, onLessonComplete: @escaping () -> Void = {}) {
        self.lessonIndex = lessonIndex
        self.group = group
        self.dayInWeek = dayInWeek
        self.onComplete = onComplete
        self.onBackToHome = onBackToHome
        self.onLessonComplete = onLessonComplete
        let dayNum = group.id * 7 + dayInWeek
        _audio = StateObject(wrappedValue: AudioPlaybackController(dayNumber: dayNum))
        _wordsWithTimestamps = State(initialValue: VocabAndTimestampsLoader.wordsWithTimestamps(groupIndex: group.id, dayInWeek: dayInWeek))
    }

    private let horizontalPadding: CGFloat = Spacing.base
    private let waveformSideMargin: CGFloat = Spacing.base
    private let coverCornerRadius: CGFloat = Radius.control

    var body: some View {
        GeometryReader { geo in
            let maxCoverWidth = geo.size.width - 2 * horizontalPadding
            VStack(spacing: 0) {
                // Cover: takes all remaining vertical space; square, capped by width (dynamic for device)
                GeometryReader { coverGeo in
                    let allocatedHeight = max(coverGeo.size.height, 100)
                    let side = min(allocatedHeight, maxCoverWidth)
                    ZStack {
                        group.theme.base
                        if group.isReviewWeek {
                            Image(systemName: "book.fill")
                                .font(AppFont.displayXL())
                                .foregroundStyle(.white.opacity(0.9))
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

                VStack(alignment: .leading, spacing: Spacing.l) {
                    // Word section: title, word grid, section label
                    VStack(alignment: .leading, spacing: Spacing.s) {
                        Text(titleText)
                            .font(AppFont.headline(.bold))
                            .foregroundStyle(AppColor.textPrimary)
                            .multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)

                        if showsFormatPicker {
                            StoryFormatPicker(selection: format, theme: group.theme, onSelect: switchFormat)
                        }

                        // Word buttons above "SAT Vocab" (theme-colored highlight); all active after first completion
                        wordButtonsGrid(currentTime: audio.currentTime, hasCompletedOnce: hasCompletedPlaybackOnce)

                        Text("SAT Vocab")
                            .font(AppFont.caption())
                            .foregroundStyle(AppColor.textSecondary)
                    }

                    // Transport section: waveform, timestamps, playback controls
                    VStack(alignment: .leading, spacing: Spacing.s) {
                        // Waveform (filled by progress), full width with side margin, fixed height
                        let progress = audio.duration > 0 ? audio.currentTime / audio.duration : 0
                        let waveformSpacing: CGFloat = 2
                        let barCount = 40
                        let waveformWidth = max(0, geo.size.width - 2 * horizontalPadding - 2 * waveformSideMargin)
                        let barWidth = waveformWidth > 0 ? max(2, (waveformWidth - waveformSpacing * CGFloat(barCount - 1)) / CGFloat(barCount)) : 2
                        HStack(spacing: waveformSpacing) {
                            ForEach(0..<barCount, id: \.self) { i in
                                RoundedRectangle(cornerRadius: 1)
                                    .fill(i < Int(progress * Double(barCount)) ? group.theme.base : AppColor.fill)
                                    .frame(width: barWidth, height: CGFloat([18, 24, 20, 28, 14, 26, 18, 22, 28, 16][i % 10]))
                            }
                        }
                        .frame(width: waveformWidth, height: 28)
                        .frame(maxWidth: .infinity)

                        HStack {
                            Text(formatTime(audio.currentTime))
                                .font(AppFont.caption().monospacedDigit())
                                .foregroundStyle(AppColor.textSecondary)
                            Spacer()
                            
                           
                            Button {
                                print("SPEED BUTTON TAPPED")

                                showSpeedOptions = true
                            } label: {
                                HStack(spacing: 6) {
                                    Image(systemName: "speedometer")
                                        .font(.system(size: 12, weight: .semibold))

                                    Text("\(audio.playbackRate.formatted())×")
                                        .font(.system(size: 14, weight: .bold))

                                    Image(systemName: "chevron.down")
                                        .font(.system(size: 9, weight: .bold))
                                }
                                .foregroundStyle(group.theme.base)
                                .frame(width: 80, height: 25)
                                .background(
                                    Capsule()
                                        .fill(group.theme.base.opacity(0.08))
                                )
                                .overlay(
                                    Capsule()
                                        .strokeBorder(group.theme.base.opacity(0.3), lineWidth: 1)
                                )
                                .contentShape(Capsule())
                            }
                            .buttonStyle(.plain)
                            .animation(nil, value: audio.playbackRate)
                            
                           
//
//                            Menu {
//                                ForEach([Float(0.75), 1, 1.25, 1.5, 1.75, 2], id: \.self) { rate in
//                                    Button {
//                                        audio.setPlaybackRate(rate)
//                                    } label: {
//                                        if audio.playbackRate == rate {
//                                            Label("\(rate.formatted())×", systemImage: "checkmark")
//                                        } else {
//                                            Text("\(rate.formatted())×")
//                                        }
//                                    }
//                                }
//                            } label: {
//                                HStack(spacing: 6) {
//                                    Image(systemName: "speedometer")
//                                        .font(.system(size: 14, weight: .semibold))
//
//                                    Text("\(audio.playbackRate.formatted())×")
//                                        .font(.system(size: 15, weight: .bold))
//
//                                    Image(systemName: "chevron.down")
//                                        .font(.system(size: 10, weight: .bold))
//                                }
//                                .foregroundStyle(group.theme.base)
//                                .padding(.horizontal, 12)
//                                .padding(.vertical, 4)
//                                .background(
//                                    Capsule()
//                                        .fill(group.theme.base.opacity(0.05))
//                                )
//                                .overlay(
//                                    Capsule()
//                                        .strokeBorder(group.theme.base.opacity(0.3), lineWidth: 1)
//                                )
//                            }////////
                            
                            Spacer()
                            
                            Text(formatTime(audio.duration))
                                .font(AppFont.caption().monospacedDigit())
                                .foregroundStyle(AppColor.textSecondary)
                        }

                        // Playback controls (compact)
                        HStack(spacing: Spacing.xl) {
                            Button { audio.skipBackward() } label: {
                                Image(systemName: "backward.fill")
                                    .font(AppFont.headline())
                                    .frame(width: 44, height: 44)
                                    .contentShape(Rectangle())
                            }
                            .foregroundStyle(AppColor.textPrimary)

                            Button { audio.togglePlayPause() } label: {
                                Image(systemName: audio.isPlaying ? "pause.fill" : "play.fill")
                                    .font(AppFont.displayXL())
                                    .frame(width: 64, height: 64)
                                    .background(Circle().fill(AppColor.fill))
                            }
                            .foregroundStyle(AppColor.textPrimary)

                            Button { audio.skipForward() } label: {
                                Image(systemName: "forward.fill")
                                    .font(AppFont.headline())
                                    .frame(width: 44, height: 44)
                                    .contentShape(Rectangle())
                            }
                            .foregroundStyle(AppColor.textPrimary)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, Spacing.m)
                    }

                    // Primary CTA: persistent bottom-anchored once exercises unlock
                    if hasCompletedPlaybackOnce {
                        Button("To Exercises!") {
                            showExerciseView = true
                        }
                        .buttonStyle(PrimaryButtonStyle(fill: group.theme.base))
                    }
                }
                .padding(.horizontal, Spacing.base)
                .padding(.top, Spacing.m)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .background(AppColor.pageBackground)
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
        
        .sheet(isPresented: $showSpeedOptions) {
            VStack(spacing: 12) {
                Text("Playback Speed")
                    .font(.headline)
                    .padding(.bottom, 8)

                ForEach([Float(0.75), 1, 1.25, 1.5, 1.75, 2], id: \.self) { rate in
                    Button {
                        audio.setPlaybackRate(rate)
                        showSpeedOptions = false
                    } label: {
                        HStack {
                            Text("\(rate.formatted())×")
                            Spacer()

                            if audio.playbackRate == rate {
                                Image(systemName: "checkmark")
                            }
                        }
                        .font(.system(size: 17))
                        .foregroundStyle(group.theme.base)
                        .frame(height: 38)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(24)
            .presentationDetents([.height(400)])
            .presentationDragIndicator(.visible)
        }
        
        .sheet(isPresented: $showStoryIntro) {
            StoryModeIntroSheet(theme: group.theme) { choice in
                showStoryIntro = false
                StoryFormat.savedChoice = choice
                apply(choice)
                Analytics.capture("lesson_format_chosen", analyticsLesson, ["source": "intro"])
            }
        }
        // Flags download after launch, so a student who opens the lesson right away
        // still gets the picker. Never interrupts a lesson that's already playing.
        .onReceive(NotificationCenter.default.publisher(for: Analytics.flagsDidLoad).receive(on: RunLoop.main)) { _ in
            guard !showsFormatPicker, !audio.isPlaying else { return }
            savePosition()
            setUpStoryMode()
        }
        .onAppear {
            progress.setCurrentLessonContext(lessonIndex: lessonIndex, screen: .audio)
            setUpStoryMode()
            audio.analyticsLesson = analyticsLesson
            Analytics.capture("lesson_opened", analyticsLesson, [
                "audio_already_completed": progress.hasCompletedAudio(lessonIndex: lessonIndex),
                "is_current_lesson": lessonIndex == progress.nextLessonIndex,
            ])
            if progress.hasCompletedAudio(lessonIndex: lessonIndex) {
                hasCompletedPlaybackOnce = true
            }
            restorePosition()
            updateNowPlayingInfo()
        }
        .onDisappear {
            progress.clearCurrentLessonContext()
            audio.pause()
            savePosition()
        }
        .onChange(of: audio.didReachEnd) { _, reached in
            if reached {
                hasCompletedPlaybackOnce = true
                progress.markAudioCompleted(lessonIndex: lessonIndex)
            }
        }
        .background {
            NavigationLink(
                destination: ExerciseView(lessonIndex: lessonIndex, group: group, dayInWeek: dayInWeek, storyFormat: format, onBackToHome: onBackToHome, onLessonComplete: onLessonComplete),
                isActive: $showExerciseView
            ) {
                EmptyView()
            }
        }
    }

    // MARK: - Story mode

    /// Shows the picker when this lesson has both formats, and the intro card the first time.
    private func setUpStoryMode() {
        guard !showsFormatPicker, StoryFormat.isPickerAvailable(day: dayNumber) else { return }
        showsFormatPicker = true
        if let choice = StoryFormat.savedChoice {
            apply(choice)
        } else {
            showStoryIntro = true
        }
    }

    private func switchFormat(to newFormat: StoryFormat) {
        guard newFormat != format else { return }
        let old = format
        let position = Int(audio.currentTime)
        audio.pause()
        savePosition()
        StoryFormat.savedChoice = newFormat
        apply(newFormat)
        Analytics.capture("format_switched", analyticsLesson,
                          ["from": old.rawValue, "to": newFormat.rawValue, "at_seconds": position])
    }

    private func apply(_ newFormat: StoryFormat) {
        guard newFormat != format else { return }
        format = newFormat
        wordsWithTimestamps = VocabAndTimestampsLoader.wordsWithTimestamps(groupIndex: group.id, dayInWeek: dayInWeek, format: newFormat)
        audio.load(format: newFormat)
        audio.analyticsLesson = analyticsLesson
        restorePosition()
    }

    private func savePosition() {
        guard !hasCompletedPlaybackOnce else { return }
        progress.saveLastAudioTimestamp(lessonIndex: lessonIndex, format: format, time: lastWordBoundaryPassed(audio.currentTime))
    }

    private func restorePosition() {
        guard !hasCompletedPlaybackOnce,
              let saved = progress.loadLastAudioTimestamp(lessonIndex: lessonIndex, format: format) else { return }
        audio.seek(to: saved)
        audio.pause()
    }

    /// Current word index: last word whose timestamp <= currentTime. -1 if none.
    private func currentWordIndex(currentTime: TimeInterval) -> Int {
        wordsWithTimestamps.lastIndex(where: { $0.timestamp <= currentTime }) ?? -1
    }

    @ViewBuilder
    private func wordButtonsGrid(currentTime: TimeInterval, hasCompletedOnce: Bool) -> some View {
        let current = currentWordIndex(currentTime: currentTime)
        let columns = [GridItem(.flexible()), GridItem(.flexible())]
        LazyVGrid(columns: columns, spacing: Spacing.s) {
            ForEach(Array(wordsWithTimestamps.enumerated()), id: \.element.id) { index, item in
                let reached = (currentTime >= item.timestamp) || hasCompletedOnce
                let isCurrent = index == current
                let state: WordChip.State = isCurrent ? .current : (reached ? .reached : .locked)
                WordChip(word: item.word, theme: group.theme, state: state) {
                    if reached { audio.seek(to: item.timestamp) }
                }
            }
        }
    }

    private var analyticsLesson: Analytics.LessonContext {
        Analytics.LessonContext(week: group.id + 1, day: dayInWeek, lessonIndex: lessonIndex, format: format.rawValue)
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
