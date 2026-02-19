//
//  AudioPlaybackController.swift
//  SAT Vocab App
//
//  Plays a single WAV from the bundle. For now uses vocabulary_lesson_Day1_2026-02-18.wav;
//  replace with per-day naming (e.g. vocabulary_lesson_Day{N}_*.wav) when multiple files exist.
//

import AVFoundation
import Combine
import SwiftUI

final class AudioPlaybackController: NSObject, ObservableObject {
    @Published var isPlaying = false
    @Published var currentTime: TimeInterval = 0
    @Published var duration: TimeInterval = 0
    /// True when playback has reached the end (used to show "To Exercises!" and keep word buttons active).
    @Published var didReachEnd = false

    private var player: AVAudioPlayer?
    private var timer: Timer?
    private let dayNumber: Int

    init(dayNumber: Int) {
        self.dayNumber = dayNumber
        super.init()
        loadAndPrepare()
    }

    deinit {
        stopTimer()
    }

    /// Resource name for the lesson WAV. For now always Day 1; later use dayNumber for vocabulary_lesson_Day{N}_*.wav.
    private func audioResourceName() -> String {
        // When you have one file per day, use: "vocabulary_lesson_Day\(dayNumber)_..." or discover by day.
        "vocabulary_lesson_Day1_2026-02-18"
    }

    private func loadAndPrepare() {
        guard let url = Bundle.main.url(forResource: audioResourceName(), withExtension: "wav") else {
            duration = 0
            return
        }
        do {
            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default)
            player = try AVAudioPlayer(contentsOf: url)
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
        startTimer()
    }

    func pause() {
        player?.pause()
        isPlaying = false
        stopTimer()
    }

    func togglePlayPause() {
        if isPlaying { pause() } else { play() }
    }

    func seek(to time: TimeInterval) {
        let t = max(0, min(time, duration))
        player?.currentTime = t
        currentTime = t
    }

    func skipBackward() {
        seek(to: currentTime - 15)
    }

    func skipForward() {
        seek(to: currentTime + 15)
    }

    private func startTimer() {
        stopTimer()
        timer = Timer.scheduledTimer(withTimeInterval: 0.25, repeats: true) { [weak self] _ in
            guard let self = self, let p = self.player else { return }
            if !p.isPlaying {
                // Player stopped: treat as reached end (we only run while playing). Freeze at duration.
                // Do not rely on p.currentTime — it can reset to 0 when playback ends.
                if self.duration > 0 {
                    self.currentTime = self.duration
                    self.didReachEnd = true
                }
                self.isPlaying = false
                self.stopTimer()
                return
            }
            self.currentTime = p.currentTime
        }
        if let t = timer { RunLoop.main.add(t, forMode: .common) }
    }

    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }
}
