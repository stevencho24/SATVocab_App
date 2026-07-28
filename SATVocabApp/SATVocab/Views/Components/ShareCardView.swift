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
import CoreImage.CIFilterBuiltins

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
            // The card is a fixed keepsake artifact — always render it light so it
            // looks identical regardless of the sender's system appearance.
            .environment(\.colorScheme, .light)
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

    /// TestFlight join link encoded into the card's QR (Steven: add a QR / app link).
    /// Offline-safe — the QR is generated on-device with CoreImage, no network.
    static let joinURL = "https://testflight.apple.com/join/4CnVskKE"

    /// Small pool of motivational quotes (Steven: add a fun quote after completion,
    /// e.g. "Rome was not built in a day"). Seeded per card so it's stable on re-render.
    private static let quotes = [
        "Rome wasn't built in a day.",
        "A word a day keeps the SAT away.",
        "Small steps, big scores.",
        "Little by little, a little becomes a lot.",
        "Every word you learn is a point you earn.",
    ]
    private var quote: String { Self.quotes[abs(seed) % Self.quotes.count] }

    /// On-device QR for `joinURL` (CoreImage, offline). `.interpolation(.none)` keeps
    /// the modules crisp when scaled up in the band.
    static func qrImage(from string: String) -> UIImage? {
        let filter = CIFilter.qrCodeGenerator()
        filter.message = Data(string.utf8)
        filter.correctionLevel = "M"
        guard let output = filter.outputImage else { return nil }
        let scaled = output.transformed(by: CGAffineTransform(scaleX: 10, y: 10))
        let context = CIContext()
        guard let cg = context.createCGImage(scaled, from: scaled.extent) else { return nil }
        return UIImage(cgImage: cg)
    }

    var body: some View {
        VStack(spacing: 0) {
            artworkArea
            perforation
            streakBand
        }
        .frame(width: Self.cardSize.width, height: Self.cardSize.height)
        .background(RoundedRectangle(cornerRadius: 26).fill(.white))
        // Hairline edge so the white card keeps its shape on light backgrounds
        // (iMessage light mode) where a shadow can't render past the transparent
        // corners of the exported PNG.
        .overlay(
            RoundedRectangle(cornerRadius: 26)
                .strokeBorder(Color.black.opacity(0.08), lineWidth: 1)
        )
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
                    // Stable ladder: large, but wraps to two lines and only mildly
                    // scales, so every card's headline stays visually consistent
                    // instead of ranging ~19–54pt with the old 0.35 scale factor.
                    .font(.system(size: 40, weight: .heavy, design: .rounded))
                    .foregroundStyle(.white)
                    .minimumScaleFactor(0.6)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
                Text(achievement.subtitle)
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.white.opacity(0.92))
            }
            .padding(16)

            // Corner wordmark — shown only when the streak band is NOT already
            // carrying the brand (streakCount == 0), so "SAT VOCAB ✦" never
            // appears twice on one card.
            if achievement.streakCount > 0 {
                VStack {
                    HStack {
                        HStack(spacing: 5) {
                            Image("AppLogo")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 16, height: 16)
                                .clipShape(RoundedRectangle(cornerRadius: 3.5, style: .continuous))
                            Text("SAT VOCAB")
                                .font(.caption2.weight(.heavy))
                                .tracking(1.5)
                                .foregroundStyle(.white)
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(Capsule().fill(.black.opacity(0.35)))
                        Spacer()
                    }
                    .padding(12)
                    Spacer()
                }
            }
        }
        .frame(width: 336, height: 442)
        // Concentric with the 26pt outer card minus the 12pt inset.
        .clipShape(RoundedRectangle(cornerRadius: 14))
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
        HStack(alignment: .center, spacing: 12) {
            VStack(alignment: .leading, spacing: 3) {
                // Streak (or wordmark when there's no streak) headline line.
                HStack(spacing: 6) {
                    if achievement.streakCount > 0 {
                        Image(systemName: "flame.fill")
                            .font(.headline)
                            .foregroundStyle(Palette.yellow600)
                        Text("\(achievement.streakCount)-day streak")
                            .font(.system(.headline, design: .rounded).weight(.bold))
                            .foregroundStyle(achievement.themeColor)
                    } else {
                        Image("AppLogo")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 20, height: 20)
                            .clipShape(RoundedRectangle(cornerRadius: 5, style: .continuous))
                        Text("SAT VOCAB")
                            .font(.system(.headline, design: .rounded).weight(.bold))
                            .tracking(1)
                            .foregroundStyle(achievement.themeColor)
                    }
                }
                // Context so a viewer knows it's SAT vocab prep (Steven: "not US History").
                Text("SAT Vocabulary Prep")
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(Color.black.opacity(0.5))
                // Fun quote (Steven).
                Text("“\(quote)”")
                    .font(.caption2.italic())
                    .foregroundStyle(Color.black.opacity(0.45))
                    .lineLimit(2)
                    .minimumScaleFactor(0.8)
            }

            Spacer(minLength: 8)

            // Scan-to-join QR (TestFlight). Crisp modules, small caption underneath.
            VStack(spacing: 3) {
                if let qr = Self.qrImage(from: Self.joinURL) {
                    Image(uiImage: qr)
                        .interpolation(.none)
                        .resizable()
                        .frame(width: 54, height: 54)
                }
                Text("Scan to try")
                    .font(.system(size: 8, weight: .semibold))
                    .foregroundStyle(Color.black.opacity(0.5))
            }
        }
        .padding(.horizontal, 16)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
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
