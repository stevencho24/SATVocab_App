//
//  MeView.swift
//  SAT Vocab App
//
//  Me tab: Mission, About Us, Privacy, Reset Progress, Contact Us. Section headers with content below.
//

import SwiftUI

struct MeView: View {
    @ObservedObject var progress: UserProgress
    @State private var showResetConfirmation = false

    var body: some View {
        NavigationStack {
            List {
                Section("Mission") {
                    Text("Master 1,000 SAT vocabulary words in 25 weeks with daily audio lessons and exercises. Build a streak and earn rewards.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                Section("About Us") {
                    Text("SAT Vocab App helps students prepare for the SAT with structured, audio-centric lessons and spaced review.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                Section("Privacy") {
                    Text("Your progress is stored locally on your device. We do not collect or share personal data.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                Section("Reset Progress") {
                    Text("Clear all progress: completed lessons, streak, and audio playback state. You will need to start over.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Button("Reset Progress", role: .destructive) {
                        showResetConfirmation = true
                    }
                }
                Section("Contact Us") {
                    Text("For support or feedback, contact us at support@satvocabapp.example.com")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Me")
            .navigationBarTitleDisplayMode(.inline)
            .alert("Are you sure?", isPresented: $showResetConfirmation) {
                Button("Cancel", role: .cancel) { }
                Button("Reset", role: .destructive) {
                    progress.resetProgress()
                }
            } message: {
                Text("This will clear all your progress. You cannot undo this.")
            }
        }
    }
}

#Preview {
    MeView(progress: UserProgress())
}
