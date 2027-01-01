//
//  AudioPlaybackController.swift
//  SAT Vocab App
//
//  Plays the lesson audio for the given day. Discovers by name: vocabulary_lesson_Day{N}_*.mp3
//  (falls back to .wav if present). Example: vocabulary_lesson_Day1_2026-04-03.mp3
//  Long stories (weeks 18–19) play LongStories/long_story_Day{N}.mp3 instead; see StoryFormat.
//

import AVFoundation
import Combine
import SwiftUI

final class AudioPlaybackController: NSObject, ObservableObject {
    @Published var isPlaying = false
    @Published private(set) var playbackRate: Float = 1.0
    @Published var currentTime: TimeInterval = 0
    @Published var duration: TimeInterval = 0
    /// True when playback has reached the end (used to show "To Exercises!" and keep word buttons active).
    @Published var didReachEnd = false
    /// Analytics context for this lesson; set by the view. Nil disables events.
    var analyticsLesson: Analytics.LessonContext?
    private var hasSentStart = false
    private var sentQuartiles = Set<Int>()
    // Skipper tracking for this visit to the lesson (resets if the student leaves and comes back).
    private var firstPlayDate: Date?
    private var lastTickDate: Date?
    private var listenedSeconds: TimeInterval = 0   // real time the audio was playing
    private var skippedSeconds: TimeInterval = 0    // audio jumped over by forward seeks
    private var forwardSeekCount = 0

    private var player: AVAudioPlayer?
    private var timer: Timer?
    private let dayNumber: Int
    private(set) var format: StoryFormat = .short

    init(dayNumber: Int) {
        self.dayNumber = dayNumber
        super.init()
        loadAndPrepare()
    }

    deinit {
        stopTimer()
    }

    /// Find lesson audio matching vocabulary_lesson_Day{N}_* (prefer mp3, then wav).
    private func audioResourceURL() -> URL? {
        if format == .long { return StoryFormat.longAudioURL(day: dayNumber) }
        let prefix = "vocabulary_lesson_Day\(dayNumber)_"
        let exact = "vocabulary_lesson_Day\(dayNumber)"
        for ext in ["mp3", "wav"] {
            guard let urls = Bundle.main.urls(forResourcesWithExtension: ext, subdirectory: nil) else { continue }
            if let match = urls.first(where: { url in
                let name = url.deletingPathExtension().lastPathComponent
                return name.hasPrefix(prefix) || name == exact
            }) {
                return match
            }
        }
        return nil
    }

    /// Switches to this lesson's other audio and starts from 0. Everything tracked per
    /// listen (progress marks, skip counts) resets, so each format reports its own.
    func load(format newFormat: StoryFormat) {
        guard newFormat != format else { return }
        pause()
        format = newFormat
        player = nil
        currentTime = 0
        didReachEnd = false
        hasSentStart = false
        sentQuartiles = []
        firstPlayDate = nil
        lastTickDate = nil
        listenedSeconds = 0
        skippedSeconds = 0
        forwardSeekCount = 0
        loadAndPrepare()
    }

    private func loadAndPrepare() {
        guard let url = audioResourceURL() else {
            duration = 0
            return
        }
        do {
            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default)
            player = try AVAudioPlayer(contentsOf: url)
            player?.enableRate = true
            player?.rate = playbackRate
            player?.prepareToPlay()
            duration = player?.duration ?? 0
        } catch {
            duration = 0
        }
    }

    func play() {
        if duration > 0, currentTime >= duration - 0.5 {
            seek(to: 0)
        }
        player?.play()
        isPlaying = true
        lastTickDate = Date()
        if firstPlayDate == nil { firstPlayDate = Date() }
        if !hasSentStart {
            hasSentStart = true
            Analytics.capture("audio_started", analyticsLesson, ["resume_at_seconds": Int(currentTime), "rate": playbackRate])
        }
        startTimer()
    }

    func pause() {
        accumulateListening()
        player?.pause()
        isPlaying = false
        stopTimer()
    }

    func togglePlayPause() {
        if isPlaying { pause() } else { play() }
    }

    func seek(to time: TimeInterval) {
        let t = max(0, min(time, duration))
        // Count forward jumps once the student has started listening (the saved-position
        // restore on open happens before play, so it isn't counted).
        if hasSentStart, t > currentTime + 1 {
            skippedSeconds += t - currentTime
            forwardSeekCount += 1
        }
        player?.currentTime = t
        currentTime = t
    }

    func skipBackward() {
        seek(to: currentTime - 15)
    }

    func skipForward() {
        seek(to: currentTime + 15)
    }
    
    func setPlaybackRate(_ rate: Float) {
        if rate != playbackRate {
            Analytics.capture("audio_speed_changed", analyticsLesson, ["from": playbackRate, "to": rate])
        }
        playbackRate = rate
        player?.rate = rate
    }

    private func startTimer() {
        stopTimer()
        timer = Timer.scheduledTimer(withTimeInterval: 0.25, repeats: true) { [weak self] _ in
            guard let self = self, let p = self.player else { return }
            if !p.isPlaying {
                // Player stopped: treat as reached end (we only run while playing). Freeze at duration.
                // Do not rely on p.currentTime — it can reset to 0 when playback ends.
                if self.duration > 0 {
                    // Analytics only counts a real finish: the last tick must have been near the end.
                    // (The app itself treats any stop as the end; e.g. an audio interruption.)
                    let lastTime = self.currentTime
                    self.accumulateListening()
                    if lastTime >= self.duration - 2 {
                        if !self.didReachEnd {
                            Analytics.capture("audio_completed", self.analyticsLesson, self.completionProperties())
                        }
                    } else {
                        Analytics.capture("audio_interrupted", self.analyticsLesson, ["at_seconds": Int(lastTime), "duration_seconds": Int(self.duration)])
                    }
                    self.currentTime = self.duration
                    self.didReachEnd = true
                }
                self.isPlaying = false
                self.stopTimer()
                return
            }
            self.accumulateListening()
            self.currentTime = p.currentTime
            self.reportProgress()
        }
        if let t = timer { RunLoop.main.add(t, forMode: .common) }
    }

    /// Adds the real time since the last tick to `listenedSeconds` while playing.
    private func accumulateListening() {
        guard isPlaying, let last = lastTickDate else { return }
        let now = Date()
        listenedSeconds += now.timeIntervalSince(last)
        lastTickDate = now
    }

    /// For finding skippers: a full listen at 1x takes about `duration_seconds`.
    /// `listened_seconds` far below `duration_seconds / rate` means the student skipped.
    private func completionProperties() -> [String: Any] {
        [
            "duration_seconds": Int(duration),
            "rate": playbackRate,
            "listened_seconds": Int(listenedSeconds.rounded()),
            "elapsed_seconds": Int((firstPlayDate.map { Date().timeIntervalSince($0) } ?? 0).rounded()),
            "skipped_seconds": Int(skippedSeconds.rounded()),
            "forward_seek_count": forwardSeekCount,
        ]
    }

    /// Sends audio_progress once each at 25/50/75% of the lesson.
    private func reportProgress() {
        guard duration > 0 else { return }
        let percent = Int(currentTime / duration * 100)
        for q in [25, 50, 75] where percent >= q && !sentQuartiles.contains(q) {
            sentQuartiles.insert(q)
            Analytics.capture("audio_progress", analyticsLesson, ["percent": q])
        }
    }

    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }
}
