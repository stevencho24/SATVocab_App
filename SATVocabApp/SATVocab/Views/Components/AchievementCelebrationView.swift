//
//  AchievementCelebrationView.swift
//  SAT Vocab App
//
//  Full-screen celebration for any Achievement: confetti rain over a
//  theme-color gradient, the photocard springs in, then share actions fade up.
//  Presented via fullScreenCover from the lesson completion screen (and any
//  future achievement trigger, e.g. streak milestones). Fully offline —
//  sharing is the system share sheet / Instagram Story pasteboard scheme.
//

import SwiftUI
import UIKit

struct AchievementCelebrationView: View {
    /// One or more cards shown back-to-back (e.g. lesson complete → 7-day streak).
    /// The dismiss control reads "Next" until the last card, then closes (Steven A2).
    let achievements: [Achievement]

    init(achievement: Achievement) { self.achievements = [achievement] }
    init(achievements: [Achievement]) { self.achievements = achievements.isEmpty ? [] : achievements }

    @Environment(\.dismiss) private var dismiss
    @State private var index = 0
    @State private var rendered: UIImage?
    @State private var cardScale: CGFloat = 0.3
    @State private var cardOffset: CGFloat = 320
    @State private var cardRotation: Double = -14
    @State private var showActions = false

    /// The card currently on screen.
    private var achievement: Achievement { achievements[min(index, achievements.count - 1)] }
    private var hasNext: Bool { index < achievements.count - 1 }

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [achievement.themeColor, achievement.themeColor.opacity(0.55)],
                startPoint: .top, endPoint: .bottom
            )
            .ignoresSafeArea()

            ConfettiView(baseColor: achievement.themeColor)
                .ignoresSafeArea()
                .allowsHitTesting(false)

            VStack(spacing: 20) {
                Spacer(minLength: 12)

                if let rendered {
                    // PNG has transparent corners — it IS the card shape; no re-clip.
                    Image(uiImage: rendered)
                        .resizable()
                        .scaledToFit()
                        .shadow(color: .black.opacity(0.3), radius: 22, y: 10)
                        .scaleEffect(cardScale)
                        .offset(y: cardOffset)
                        .rotationEffect(.degrees(cardRotation))
                }

                Spacer(minLength: 12)

                actions
                    .opacity(showActions ? 1 : 0)
                    .offset(y: showActions ? 0 : 24)
            }
            .padding(.horizontal, 28)
            .padding(.bottom, 24)

            VStack {
                HStack {
                    Spacer()
                    // "Next" advances through queued cards; only the last card closes.
                    Button {
                        if hasNext { advance() } else { dismiss() }
                    } label: {
                        if hasNext {
                            HStack(spacing: 4) {
                                Text("Next")
                                Image(systemName: "arrow.right")
                            }
                            .font(.headline.weight(.bold))
                            .foregroundStyle(.white)
                            .padding(.horizontal, Spacing.base)
                            .frame(height: 44)
                            .background(Capsule().fill(.white.opacity(0.22)))
                            .contentShape(Capsule())
                        } else {
                            Image(systemName: "xmark")
                                .font(.headline.weight(.bold))
                                .foregroundStyle(.white)
                                .frame(width: 44, height: 44)
                                .background(Circle().fill(.white.opacity(0.22)))
                                .contentShape(Circle())
                        }
                    }
                }
                .padding(.horizontal, Spacing.base)
                Spacer()
            }
        }
        .animation(.easeInOut(duration: 0.3), value: index)
        .onAppear { presentCurrentCard() }
    }

    /// Render the current card and play its spring-in + actions fade.
    private func presentCurrentCard() {
        rendered = ShareCardView.renderImage(achievement: achievement)
        withAnimation(.spring(response: 0.55, dampingFraction: 0.62).delay(0.1)) {
            cardScale = 1.0
            cardOffset = 0
            cardRotation = -2
        }
        withAnimation(.easeOut(duration: 0.35).delay(0.55)) {
            showActions = true
        }
    }

    /// Advance to the next queued card: reset the entrance state, then present it.
    private func advance() {
        showActions = false
        cardScale = 0.3
        cardOffset = 320
        cardRotation = -14
        index += 1
        presentCurrentCard()
    }

    private var actions: some View {
        VStack(spacing: 10) {
            if let rendered {
                ShareLink(
                    item: ShareCardImage(image: rendered),
                    // The card image gets cropped in iMessage previews, so a short
                    // first-person line travels with it and carries the message.
                    message: Text(achievement.shareText),
                    preview: SharePreview(achievement.headline, image: Image(uiImage: rendered))
                ) {
                    // Primary CTA: white fill on the colored gradient is the
                    // highest-contrast treatment; themeColor is always deep enough
                    // for legible label text now.
                    Label("Share", systemImage: "square.and.arrow.up")
                        .font(AppFont.headline(.bold))
                        .foregroundStyle(achievement.themeColor)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, Spacing.base)
                        .background(RoundedRectangle(cornerRadius: Radius.control, style: .continuous).fill(.white))
                }

                if InstagramStoryShare.isAvailable {
                    Button {
                        InstagramStoryShare.shareSticker(rendered, themeColor: achievement.themeColor)
                    } label: {
                        // Secondary: translucent white fill reads on a busy confetti
                        // background better than a thin stroke (FINISH-6 / HIER-16).
                        Label("Share to Instagram Story", systemImage: "camera.circle.fill")
                            .font(AppFont.headline())
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, Spacing.base)
                            .background(RoundedRectangle(cornerRadius: Radius.control, style: .continuous).fill(.white.opacity(0.18)))
                    }
                }

                Text("Flex to your friends and family")
                    .font(AppFont.footnote(.semibold))
                    .foregroundStyle(.white.opacity(0.92))
                    .padding(.top, Spacing.xs)
            }
        }
    }
}

// MARK: - Confetti

/// Lightweight looping confetti rain (Canvas + TimelineView, no per-piece views).
private struct ConfettiView: View {
    private struct Piece {
        let x: Double        // 0…1 across the width
        let phase: Double    // time offset so pieces don't fall in sync
        let speed: Double    // points per second
        let drift: Double    // horizontal sway amplitude
        let spin: Double     // radians per second
        let size: Double
        let colorIndex: Int
    }

    private let colors: [Color]
    private let pieces: [Piece]

    init(baseColor: Color) {
        // Fixed bright, high-contrast set so confetti stays visible on ANY theme
        // band (the old .mint/.pink vanished on matching gradients).
        colors = [baseColor, .white, Palette.yellow400, Palette.purple100, Palette.green200, Palette.red100]
        pieces = (0..<70).map { _ in
            Piece(
                x: .random(in: 0...1),
                phase: .random(in: 0...20),
                speed: .random(in: 90...220),
                drift: .random(in: 12...38),
                spin: .random(in: 1.5...5),
                size: .random(in: 7...13),
                colorIndex: Int.random(in: 0..<6)
            )
        }
    }

    var body: some View {
        TimelineView(.animation) { timeline in
            Canvas { context, size in
                let t = timeline.date.timeIntervalSinceReferenceDate
                let travel = size.height + 40
                for piece in pieces {
                    let elapsed = t + piece.phase
                    let y = (elapsed * piece.speed).truncatingRemainder(dividingBy: travel) - 20
                    let x = piece.x * size.width + sin(elapsed * 2) * piece.drift
                    context.drawLayer { layer in
                        layer.translateBy(x: x, y: y)
                        layer.rotate(by: .radians(elapsed * piece.spin))
                        let rect = CGRect(x: -piece.size / 2, y: -piece.size / 4,
                                          width: piece.size, height: piece.size / 2)
                        layer.fill(Path(roundedRect: rect, cornerRadius: 1.5),
                                   with: .color(colors[piece.colorIndex].opacity(0.9)))
                    }
                }
            }
        }
    }
}

#Preview {
    AchievementCelebrationView(
        achievement: .lessonComplete(
            group: LessonGroup.allGroups(totalLessons: 175)[1],
            dayNumber: 9,
            streakCount: 5
        )
    )
}
