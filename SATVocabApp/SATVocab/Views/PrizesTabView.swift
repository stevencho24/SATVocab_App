//
//  PrizesTabView.swift
//  SAT Vocab App
//
//  Prizes tab: Next Prize (one, top) + Earned Prizes (grid blocks). Next Prize uses same data as homepage popup.
//

import SwiftUI

struct PrizesTabView: View {
    @EnvironmentObject var progress: UserProgress
    @State private var qrPopupPrize: PrizeInfo?
    @State private var showStreakShare = false

    /// Placeholder earned prizes for layout; replace with real data when earned.
    private var earnedPrizes: [EarnedPrizeEntry] {
        [] // Add progress.earnedPrizes when implemented
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.l) {
                    // Next Prize — one block, centered at top
                    Section {
                        VStack(spacing: Spacing.s) {
                            nextPrizeBlock(prize: progress.nextPrize)
                        }
                        .frame(maxWidth: .infinity)
                    } header: {
                        Text("Next Prize")
                            .font(AppFont.caption(.semibold))
                            .tracking(0.5)
                            .foregroundStyle(AppColor.textSecondary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }

                    // Share your current streak any time (Steven PR#1 feedback).
                    if progress.streakCount > 0 {
                        VStack(spacing: Spacing.s) {
                            Button { showStreakShare = true } label: {
                                Label("Share my streak", systemImage: "square.and.arrow.up")
                            }
                            .buttonStyle(PrimaryButtonStyle())
                            Text("Flex to your friends and family")
                                .font(AppFont.footnote())
                                .foregroundStyle(AppColor.textSecondary)
                        }
                        .frame(maxWidth: 320)
                        .frame(maxWidth: .infinity)
                    }

                    // Earned Prizes — grid in two columns
                    Section {
                        if earnedPrizes.isEmpty {
                            EmptyState(
                                title: "No prizes earned yet",
                                systemImage: "gift",
                                message: "Complete a 7-day streak to earn your first prize!"
                            )
                        } else {
                            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: Spacing.base) {
                                ForEach(earnedPrizes) { entry in
                                    earnedPrizeBlock(entry: entry)
                                }
                            }
                        }
                    } header: {
                        Text("Earned Prizes")
                            .font(AppFont.caption(.semibold))
                            .tracking(0.5)
                            .foregroundStyle(AppColor.textSecondary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
                .padding(Spacing.base)
            }
            .background(AppColor.pageBackground)
            .navigationTitle("Prizes")
            .navigationBarTitleDisplayMode(.inline)
            .sheet(isPresented: Binding(
                get: { qrPopupPrize != nil },
                set: { if !$0 { qrPopupPrize = nil } }
            )) {
                if let prize = qrPopupPrize {
                    PrizeDetailSheet(prize: prize, streakDays: progress.streakCount, completedDays: progress.completedDays, frozenDays: progress.frozenDays)
                }
            }
            .fullScreenCover(isPresented: $showStreakShare) {
                AchievementCelebrationView(achievement: .streakMilestone(days: progress.streakCount))
            }
        }
    }

    private func nextPrizeBlock(prize: PrizeInfo) -> some View {
        VStack(alignment: .leading, spacing: Spacing.m) {
            RoundedRectangle(cornerRadius: Radius.control, style: .continuous)
                .fill(AppColor.fill)
                .frame(height: 120)
                .overlay {
                    HeroIcon(systemName: "gift.fill",
                             size: HeroIconSize.sheet,
                             color: AppColor.prizeDeep)
                }
            Text("\(progress.daysToCoupon) days to coupon")
                .font(AppFont.caption(.semibold))
                .foregroundStyle(AppColor.prizeDeep)
                .padding(.vertical, Spacing.xs)
                .padding(.horizontal, Spacing.s)
                .background(AppColor.prizeTint, in: Capsule())
            Text(prize.storeName)
                .font(AppFont.headline())
                .foregroundStyle(AppColor.textPrimary)
            Text("Discount: \(prize.discountAmount)")
                .font(AppFont.footnote())
                .foregroundStyle(AppColor.successText)
            Text("Expires: \(prize.expirationDate)")
                .font(AppFont.caption())
                .foregroundStyle(AppColor.textSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
        .frame(maxWidth: 320)
    }

    private func earnedPrizeBlock(entry: EarnedPrizeEntry) -> some View {
        Button {
            qrPopupPrize = entry.prize
        } label: {
            VStack(alignment: .leading, spacing: Spacing.s) {
                RoundedRectangle(cornerRadius: Radius.chip, style: .continuous)
                    .fill(AppColor.fill)
                    .frame(height: 80)
                    .overlay {
                        Image(systemName: "ticket.fill")
                            .font(AppFont.title())
                            .foregroundStyle(AppColor.prizeDeep)
                    }
                Text(entry.prize.storeName)
                    .font(AppFont.footnote(.semibold))
                    .foregroundStyle(AppColor.textPrimary)
                Text("Earned: \(entry.dateEarned)")
                    .font(AppFont.caption())
                    .foregroundStyle(AppColor.textSecondary)
                Text("Expires: \(entry.prize.expirationDate)")
                    .font(AppFont.caption())
                    .foregroundStyle(AppColor.textSecondary)
                Text("For discount, show store this QR code!")
                    .font(AppFont.caption(.semibold))
                    .foregroundStyle(AppColor.prizeDeep)
                    .multilineTextAlignment(.leading)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .cardStyle(padding: Spacing.m)
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    PrizesTabView()
        .environmentObject(UserProgress())
}
