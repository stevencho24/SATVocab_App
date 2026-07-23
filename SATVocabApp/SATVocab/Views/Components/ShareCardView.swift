//
//  ShareCardView.swift
//  SAT Vocab App
//
//  Photocard-style achievement card (K-pop photocard / photo-booth look) for
//  sharing to Instagram, iMessage, or parents. Minimal text: the achievement
//  headline and the streak. Rendered fully on-device with ImageRenderer — no
//  network. Photo from the asset catalog; theme-color gradient fallback.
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
    let achievement: Achievement

    /// Design size in points; rendered at 3x → 1080×1680 px (portrait, story/feed friendly).
    static let cardSize = CGSize(width: 360, height: 560)

    /// Renders the card to a UIImage for the share sheet. Call on the main actor
    /// (ImageRenderer requirement).
    @MainActor
    static func renderImage(achievement: Achievement) -> UIImage? {
        let card = ShareCardView(achievement: achievement)
            .frame(width: cardSize.width, height: cardSize.height)
        let renderer = ImageRenderer(content: card)
        renderer.scale = 3
        renderer.proposedSize = ProposedViewSize(cardSize)
        return renderer.uiImage
    }

    private var photo: UIImage? {
        guard case .photo(let name?) = achievement.artwork else { return nil }
        return UIImage(named: name)
    }

    var body: some View {
        VStack(spacing: 0) {
            photoArea
            streakBand
        }
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 22))
        .overlay(
            RoundedRectangle(cornerRadius: 22)
                .strokeBorder(achievement.themeColor.opacity(0.25), lineWidth: 1)
        )
        .padding(10)
        .background(.white)
    }

    // MARK: - Photo (fills the card) in a polaroid-style frame

    private var photoArea: some View {
        ZStack(alignment: .bottomLeading) {
            Group {
                if let photo {
                    Image(uiImage: photo)
                        .resizable()
                        .scaledToFill()
                } else {
                    LinearGradient(
                        colors: [achievement.themeColor, achievement.themeColor.opacity(0.55)],
                        startPoint: .topLeading, endPoint: .bottomTrailing
                    )
                }
            }
            .frame(width: 340, height: 448)
            .clipped()

            // Monthly recap: mini calendar panel over the gradient.
            if case .calendar(let completedDays, let month) = achievement.artwork {
                VStack {
                    StreakCalendarView(
                        completedDays: completedDays,
                        accentColor: achievement.themeColor,
                        compact: true,
                        initialMonth: month
                    )
                    .padding(14)
                    .background(RoundedRectangle(cornerRadius: 14).fill(.white))
                    .padding(.horizontal, 36)
                    .padding(.top, 52)
                    Spacer()
                }
            }

            // Legibility gradient behind the headline.
            LinearGradient(
                colors: [.clear, .clear, .black.opacity(0.55)],
                startPoint: .top, endPoint: .bottom
            )

            VStack(alignment: .leading, spacing: 2) {
                Text(achievement.headline)
                    .font(.system(size: 54, weight: .heavy, design: .rounded))
                    .foregroundStyle(.white)
                    .minimumScaleFactor(0.35)
                    .lineLimit(1)
                Text(achievement.subtitle)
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
                }
                .padding(12)
                Spacer()
            }
        }
        .frame(width: 340, height: 448)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .padding(.top, 10)
        .padding(.horizontal, 10)
    }

    // MARK: - Streak band: the card's only stat

    private var streakBand: some View {
        HStack(spacing: 8) {
            if achievement.streakCount > 0 {
                Image(systemName: "flame.fill")
                    .font(.title2)
                    .foregroundStyle(.orange)
                Text("\(achievement.streakCount)-day streak")
                    .font(.system(.title2, design: .rounded).weight(.bold))
                    .foregroundStyle(achievement.themeColor)
            } else {
                Text("SAT VOCAB ✦")
                    .font(.system(.title3, design: .rounded).weight(.bold))
                    .tracking(1.5)
                    .foregroundStyle(achievement.themeColor)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 22)
    }
}

#Preview {
    ShareCardView(
        achievement: .lessonComplete(
            group: LessonGroup.allGroups(totalLessons: 175)[1],
            dayNumber: 9,
            streakCount: 5
        )
    )
    .frame(width: ShareCardView.cardSize.width, height: ShareCardView.cardSize.height)
}
