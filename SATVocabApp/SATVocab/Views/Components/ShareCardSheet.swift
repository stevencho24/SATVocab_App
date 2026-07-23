//
//  ShareCardSheet.swift
//  SAT Vocab App
//
//  Slide-up sheet showing the completion photocard with share actions:
//  system share sheet (iMessage/Instagram/Save/parents) and, when available,
//  a direct "Share to Instagram Story" button (InstagramStoryShare).
//  Card is rendered on-device; nothing leaves the phone until the user sends.
//

import SwiftUI
import UIKit

struct ShareCardSheet: View {
    let group: LessonGroup
    /// Global 1-based day number (1–175).
    let dayNumber: Int
    let correctCount: Int
    let totalQuestions: Int
    let streakCount: Int
    let wordsMastered: Int

    @Environment(\.dismiss) private var dismiss
    @State private var rendered: UIImage?

    var body: some View {
        VStack(spacing: 16) {
            Capsule()
                .fill(Color(.systemGray4))
                .frame(width: 36, height: 5)
                .padding(.top, 10)

            Text("Share your win")
                .font(.headline)

            if let rendered {
                Image(uiImage: rendered)
                    .resizable()
                    .scaledToFit()
                    .clipShape(RoundedRectangle(cornerRadius: 18))
                    .shadow(color: .black.opacity(0.18), radius: 14, y: 6)
                    .frame(maxHeight: 380)
            } else {
                ProgressView()
                    .frame(maxHeight: 380)
            }

            VStack(spacing: 10) {
                if let rendered {
                    ShareLink(
                        item: ShareCardImage(image: rendered),
                        preview: SharePreview("Day \(dayNumber) complete!", image: Image(uiImage: rendered))
                    ) {
                        Label("Share…", systemImage: "square.and.arrow.up")
                            .font(.headline)
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(RoundedRectangle(cornerRadius: 14).fill(group.themeColor))
                    }

                    if InstagramStoryShare.isAvailable {
                        Button {
                            InstagramStoryShare.shareSticker(rendered, themeColor: group.themeColor)
                        } label: {
                            Label("Share to Instagram Story", systemImage: "camera.circle.fill")
                                .font(.headline)
                                .foregroundStyle(group.themeColor)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(
                                    RoundedRectangle(cornerRadius: 14)
                                        .strokeBorder(group.themeColor, lineWidth: 1.5)
                                )
                        }
                    }
                }
            }
            .padding(.horizontal, 24)

            Text("Made on your phone — nothing is uploaded until you hit send.")
                .font(.caption2)
                .foregroundStyle(.secondary)
                .padding(.bottom, 16)
        }
        .presentationDetents([.large])
        .onAppear {
            rendered = ShareCardView.renderImage(
                group: group, dayNumber: dayNumber, correctCount: correctCount,
                totalQuestions: totalQuestions, streakCount: streakCount,
                wordsMastered: wordsMastered
            )
        }
    }
}

#Preview {
    ShareCardSheet(
        group: LessonGroup.allGroups(totalLessons: 175)[1],
        dayNumber: 9,
        correctCount: 18,
        totalQuestions: 20,
        streakCount: 5,
        wordsMastered: 80
    )
}
