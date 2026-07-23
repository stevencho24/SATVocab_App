//
//  ShareCardView.swift
//  SAT Vocab App
//
//  Photocard-style achievement card (K-pop photocard / photo-booth keepsake)
//  for sharing to Instagram, iMessage, or parents. Rendered fully on-device
//  with ImageRenderer (transparent corners — the PNG is the final card shape,
//  no re-clipping downstream). Artwork: week theme photo, or a bespoke
//  mesh-gradient + emblem + sparkle composition for non-photo achievements —
//  mesh warp and sparkle placement are seeded from the headline so each card
//  prints slightly differently, like a real photo booth.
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

    /// Renders the card to a UIImage for the share sheet. Transparent outside
    /// the rounded card shape. Call on the main actor (ImageRenderer requirement).
    @MainActor
    static func renderImage(achievement: Achievement) -> UIImage? {
        let card = ShareCardView(achievement: achievement)
            .frame(width: cardSize.width, height: cardSize.height)
        let renderer = ImageRenderer(content: card)
        renderer.scale = 3
        renderer.isOpaque = false
        renderer.proposedSize = ProposedViewSize(cardSize)
        return renderer.uiImage
    }

    /// Deterministic seed from the headline (String.hashValue is per-process randomized).
    private var seed: Int {
        achievement.headline.unicodeScalars.reduce(7) { $0 &* 31 &+ Int($1.value) }
    }

    var body: some View {
        VStack(spacing: 0) {
            artworkArea
            perforation
            streakBand
        }
        .frame(width: Self.cardSize.width, height: Self.cardSize.height)
        .background(RoundedRectangle(cornerRadius: 26).fill(.white))
        .clipShape(RoundedRectangle(cornerRadius: 26))
    }

    // MARK: - Artwork (photo, or mesh + emblem + sparkles)

    private var photo: UIImage? {
        guard case .photo(let name?) = achievement.artwork else { return nil }
        return UIImage(named: name)
    }

    private var artworkArea: some View {
        ZStack(alignment: .bottomLeading) {
            Group {
                if let photo {
                    Image(uiImage: photo)
                        .resizable()
                        .scaledToFill()
                } else {
                    meshBackdrop
                }
            }
            .frame(width: 336, height: 442)
            .clipped()

            if photo == nil {
                dotTexture
                SparkleField(seed: seed)
            }

            switch achievement.artwork {
            case .emblem(let systemName):
                emblemComposition(systemName)
            case .calendar(let completedDays, let month):
                VStack {
                    StreakCalendarView(
                        completedDays: completedDays,
                        accentColor: achievement.themeColor,
                        compact: true,
                        initialMonth: month
                    )
                    .padding(14)
                    .background(RoundedRectangle(cornerRadius: 14).fill(.white))
                    .shadow(color: .black.opacity(0.18), radius: 10, y: 4)
                    .rotationEffect(.degrees(-2))
                    .padding(.horizontal, 34)
                    .padding(.top, 48)
                    Spacer()
                }
            case .photo:
                EmptyView()
            }

            // Legibility scrim behind the headline.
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
        .frame(width: 336, height: 442)
        .clipShape(RoundedRectangle(cornerRadius: 18))
        .padding(.top, 12)
        .padding(.horizontal, 12)
    }

    /// Seeded 3×3 mesh gradient in the theme color family — soft, deep, alive.
    private var meshBackdrop: some View {
        var rng = SeededRandom(seed: seed)
        let base = achievement.themeColor
        let light = base.blended(with: .white, fraction: 0.45)
        let deep = base.blended(with: .black, fraction: 0.35)
        let glow = base.blended(with: .white, fraction: 0.7)
        // Interior control points drift per-card; edges stay pinned.
        let mx = Float(0.35 + rng.next() * 0.3)
        let my = Float(0.35 + rng.next() * 0.3)
        return MeshGradient(
            width: 3, height: 3,
            points: [
                [0, 0], [0.5, 0], [1, 0],
                [0, 0.5], [mx, my], [1, 0.5],
                [0, 1], [0.5, 1], [1, 1],
            ],
            colors: [
                light, glow, base,
                base, light, deep,
                deep, base, deep,
            ]
        )
    }

    /// Photo-booth print texture: faint white dot grid.
    private var dotTexture: some View {
        Canvas { context, size in
            let step: CGFloat = 16
            var y: CGFloat = 6
            while y < size.height {
                var x: CGFloat = 6
                while x < size.width {
                    context.fill(
                        Path(ellipseIn: CGRect(x: x, y: y, width: 2, height: 2)),
                        with: .color(.white.opacity(0.10))
                    )
                    x += step
                }
                y += step
            }
        }
        .allowsHitTesting(false)
    }

    /// Sticker-style motif: a ghost echo behind a big glowing symbol, slightly tilted.
    private func emblemComposition(_ systemName: String) -> some View {
        VStack {
            Spacer()
            ZStack {
                Image(systemName: systemName)
                    .font(.system(size: 150, weight: .bold))
                    .foregroundStyle(.white.opacity(0.16))
                    .rotationEffect(.degrees(10))
                    .offset(x: 26, y: 14)
                Image(systemName: systemName)
                    .font(.system(size: 118, weight: .bold))
                    .foregroundStyle(.white)
                    .shadow(color: .black.opacity(0.22), radius: 14, y: 6)
                    .rotationEffect(.degrees(-6))
            }
            .frame(maxWidth: .infinity)
            .padding(.bottom, 168)
            Spacer()
        }
    }

    // MARK: - Photo-strip perforation + streak band

    private var perforation: some View {
        HStack(spacing: 6) {
            ForEach(0..<24, id: \.self) { _ in
                Circle()
                    .fill(achievement.themeColor.opacity(0.18))
                    .frame(width: 4, height: 4)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 12)
    }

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
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - Sparkle field (seeded, photo-booth sticker energy)

private struct SparkleField: View {
    let seed: Int

    var body: some View {
        var rng = SeededRandom(seed: seed &+ 101)
        let sparkles: [(x: CGFloat, y: CGFloat, size: CGFloat, opacity: CGFloat, glyph: String)] =
            (0..<9).map { _ in
                (x: CGFloat(rng.next()),
                 y: CGFloat(rng.next() * 0.62),
                 size: CGFloat(10 + rng.next() * 16),
                 opacity: CGFloat(0.35 + rng.next() * 0.5),
                 glyph: rng.next() > 0.5 ? "✦" : "✧")
            }
        return GeometryReader { geo in
            ForEach(sparkles.indices, id: \.self) { i in
                let s = sparkles[i]
                Text(s.glyph)
                    .font(.system(size: s.size))
                    .foregroundStyle(.white.opacity(s.opacity))
                    .position(x: s.x * geo.size.width, y: 20 + s.y * geo.size.height)
            }
        }
        .allowsHitTesting(false)
    }
}

// MARK: - Helpers

/// Tiny xorshift PRNG — deterministic per seed so a card always renders the same.
private struct SeededRandom {
    private var state: UInt64
    init(seed: Int) { state = UInt64(bitPattern: Int64(seed)) &+ 0x9E37_79B9_7F4A_7C15 }
    mutating func next() -> Double {
        state ^= state << 13
        state ^= state >> 7
        state ^= state << 17
        return Double(state % 10_000) / 10_000
    }
}

private extension Color {
    /// Blend toward another color in RGB space (fraction 0 = self, 1 = other).
    func blended(with other: Color, fraction: CGFloat) -> Color {
        let a = UIColor(self), b = UIColor(other)
        var (r1, g1, b1, o1): (CGFloat, CGFloat, CGFloat, CGFloat) = (0, 0, 0, 0)
        var (r2, g2, b2, o2): (CGFloat, CGFloat, CGFloat, CGFloat) = (0, 0, 0, 0)
        a.getRed(&r1, green: &g1, blue: &b1, alpha: &o1)
        b.getRed(&r2, green: &g2, blue: &b2, alpha: &o2)
        return Color(red: r1 + (r2 - r1) * fraction,
                     green: g1 + (g2 - g1) * fraction,
                     blue: b1 + (b2 - b1) * fraction)
    }
}

#Preview("Photo card") {
    ShareCardView(
        achievement: .lessonComplete(
            group: LessonGroup.allGroups(totalLessons: 175)[1],
            dayNumber: 9,
            streakCount: 5
        )
    )
    .padding()
    .background(.gray)
}

#Preview("Emblem card") {
    ShareCardView(achievement: .streakMilestone(days: 30))
        .padding()
        .background(.gray)
}
