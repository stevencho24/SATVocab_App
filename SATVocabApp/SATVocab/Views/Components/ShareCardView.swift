//
//  ShareCardView.swift
//  SAT Vocab App
//
//  Photocard-style lesson-completion card (K-pop photocard / photo-booth look)
//  for sharing to Instagram, iMessage, or parents. Rendered fully on-device
//  with ImageRenderer — no network. Uses the week's theme image
//  (Week{N}Theme asset); falls back to a theme-color gradient (review weeks
//  or missing photo).
//

import SwiftUI
import UIKit

/// Share-sheet payload: the rendered card as a PNG. Keeps sharing fully local;
/// the OS share sheet handles Instagram/iMessage/Save if installed.
struct ShareCardImage: Transferable {
    let image: UIImage

    static var transferRepresentation: some TransferRepresentation {
        DataRepresentation(exportedContentType: .png) { card in
            card.image.pngData() ?? Data()
        }
    }
}

struct ShareCardView: View {
    let group: LessonGroup
    /// Global 1-based day number (1–175).
    let dayNumber: Int
    let correctCount: Int
    let totalQuestions: Int
    let streakCount: Int
    let wordsMastered: Int
    let date: Date

    /// Design size in points; rendered at 3x → 1080×1680 px (portrait, story/feed friendly).
    static let cardSize = CGSize(width: 360, height: 560)

    /// Renders the card to a UIImage for the share sheet. Call on the main actor
    /// (ImageRenderer requirement).
    @MainActor
    static func renderImage(group: LessonGroup, dayNumber: Int, correctCount: Int,
                            totalQuestions: Int, streakCount: Int, wordsMastered: Int) -> UIImage? {
        let card = ShareCardView(
            group: group, dayNumber: dayNumber, correctCount: correctCount,
            totalQuestions: totalQuestions, streakCount: streakCount,
            wordsMastered: wordsMastered, date: Date()
        )
        .frame(width: cardSize.width, height: cardSize.height)
        let renderer = ImageRenderer(content: card)
        renderer.scale = 3
        renderer.proposedSize = ProposedViewSize(cardSize)
        return renderer.uiImage
    }

    private var themeImage: UIImage? {
        guard !group.isReviewWeek else { return nil }
        return UIImage(named: "Week\(group.id + 1)Theme")
    }

    var body: some View {
        VStack(spacing: 0) {
            photoArea
            captionBand
        }
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 22))
        .overlay(
            RoundedRectangle(cornerRadius: 22)
                .strokeBorder(group.themeColor.opacity(0.25), lineWidth: 1)
        )
        .padding(10)
        .background(.white)
    }

    // MARK: - Photo (top ~70%): theme image in a polaroid-style frame

    private var photoArea: some View {
        ZStack(alignment: .bottomLeading) {
            Group {
                if let image = themeImage {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                } else {
                    LinearGradient(
                        colors: [group.themeColor, group.themeColor.opacity(0.55)],
                        startPoint: .topLeading, endPoint: .bottomTrailing
                    )
                }
            }
            .frame(width: 340, height: 390)
            .clipped()

            // Legibility gradient behind the big day number.
            LinearGradient(
                colors: [.clear, .clear, .black.opacity(0.55)],
                startPoint: .top, endPoint: .bottom
            )

            VStack(alignment: .leading, spacing: 2) {
                Text("DAY \(dayNumber)")
                    .font(.system(size: 54, weight: .heavy, design: .rounded))
                    .foregroundStyle(.white)
                Text("Week \(group.id + 1) · \(group.name)")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.white.opacity(0.92))
            }
            .padding(16)

            VStack {
                HStack {
                    Text("SAT VOCAB ✦")
                        .font(.caption2.weight(.heavy))
                        .tracking(1.5)
                        .foregroundStyle(.white)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(Capsule().fill(.black.opacity(0.35)))
                    Spacer()
                    if streakCount > 0 {
                        Label("\(streakCount)", systemImage: "flame.fill")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(.orange)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(Capsule().fill(.white))
                    }
                }
                .padding(12)
                Spacer()
            }
        }
        .frame(width: 340, height: 390)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .padding(.top, 10)
        .padding(.horizontal, 10)
    }

    // MARK: - Caption band (bottom ~30%): photocard-style handwriting + stats

    private var captionBand: some View {
        VStack(spacing: 10) {
            Text("You did it! ✦")
                .font(.system(.title2, design: .serif).weight(.semibold).italic())
                .foregroundStyle(group.themeColor)

            HStack(spacing: 0) {
                stat(value: "\(correctCount)/\(totalQuestions)", label: "correct")
                statDivider
                stat(value: "\(wordsMastered)", label: "words")
                statDivider
                stat(value: "\(streakCount) day\(streakCount == 1 ? "" : "s")", label: "streak")
            }

            Text("\(date.formatted(date: .abbreviated, time: .omitted)) · 1,000 SAT words in 25 weeks")
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 18)
    }

    private func stat(value: String, label: String) -> some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.system(.headline, design: .rounded).weight(.bold))
                .foregroundStyle(.primary)
            Text(label)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }

    private var statDivider: some View {
        Rectangle()
            .fill(Color(.systemGray4))
            .frame(width: 1, height: 28)
    }
}

#Preview {
    ShareCardView(
        group: LessonGroup.allGroups(totalLessons: 175)[1],
        dayNumber: 9,
        correctCount: 18,
        totalQuestions: 20,
        streakCount: 5,
        wordsMastered: 80,
        date: Date()
    )
    .frame(width: ShareCardView.cardSize.width, height: ShareCardView.cardSize.height)
}
