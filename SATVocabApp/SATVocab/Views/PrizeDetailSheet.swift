//
//  PrizeDetailSheet.swift
//  SAT Vocab App
//
//  Slide-up sheet: QR code, cafe name, discount, location, expiration, coupon image.
//

import SwiftUI
import UIKit

struct PrizeDetailSheet: View {
    let prize: PrizeInfo
    /// When set, shown under the title (e.g. "3 days to coupon").
    var daysToCoupon: Int? = nil
    /// Current streak; when > 0, shows a "Share my streak" CTA (Steven PR#1 feedback).
    var streakDays: Int? = nil
    /// Completed / frozen days for the embedded streak calendar (Steven A7 — he
    /// liked the calendar and wanted it in the Prize-button view too).
    var completedDays: Set<Date> = []
    var frozenDays: Set<Date> = []
    @Environment(\.dismiss) private var dismiss
    @State private var showStreakShare = false

    private let cornerRadius: CGFloat = Radius.card
    private let horizontalPadding: CGFloat = Spacing.base

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.base) {
                    if let days = daysToCoupon {
                        countdownBanner(days: days)
                    }

                    if let streak = streakDays, streak > 0 {
                        shareStreakSection
                    }

                    if !completedDays.isEmpty {
                        streakCalendarSection
                    }

                    if let imageName = prize.couponImageName {
                        couponImageSection(systemName: imageName)
                    }

                    storeInfoSection
                    qrCodeSection
                }
                .padding(horizontalPadding)
                .padding(.vertical, Spacing.base)
            }
            .background(AppColor.pageBackground)
            .navigationTitle("7-Day Streak Prize")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .fontWeight(.semibold)
                }
            }
            .fullScreenCover(isPresented: $showStreakShare) {
                AchievementCelebrationView(achievement: .streakMilestone(days: streakDays ?? 0))
            }
        }
    }

    private var streakCalendarSection: some View {
        VStack(alignment: .leading, spacing: Spacing.s) {
            Text("Your streak")
                .font(AppFont.footnote(.semibold))
                .foregroundStyle(AppColor.textSecondary)
            StreakCalendarView(completedDays: completedDays, frozenDays: frozenDays)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
    }

    private var shareStreakSection: some View {
        VStack(spacing: Spacing.s) {
            Button { showStreakShare = true } label: {
                Label("Share my streak", systemImage: "square.and.arrow.up")
            }
            .buttonStyle(PrimaryButtonStyle())
            Text("Flex to your friends and family")
                .font(AppFont.footnote())
                .foregroundStyle(AppColor.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .cardStyle()
    }

    private func countdownBanner(days: Int) -> some View {
        Banner(tint: AppColor.prizeTint, textColor: AppColor.prizeDeep) {
            HStack(spacing: Spacing.s) {
                Image(systemName: "clock.badge.checkmark")
                    .font(AppFont.headline())
                Text("\(days) days to coupon")
                    .font(AppFont.footnote(.semibold))
            }
            .frame(maxWidth: .infinity)
        }
    }

    private func couponImageSection(systemName: String) -> some View {
        HeroIcon(systemName: systemName,
                 size: HeroIconSize.screen,
                 color: AppColor.prizeDeep,
                 circleFill: AppColor.prizeTint)
            .frame(maxWidth: .infinity)
            .padding(.vertical, Spacing.l)
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(AppColor.cardBackground)
            )
    }

    private var storeInfoSection: some View {
        VStack(alignment: .leading, spacing: Spacing.m) {
            Text(prize.storeName)
                .font(AppFont.title())
                .foregroundStyle(AppColor.textPrimary)

            Label(prize.discountAmount, systemImage: "tag.fill")
                .font(AppFont.headline())
                .foregroundStyle(AppColor.successText)

            HStack(alignment: .top, spacing: Spacing.s) {
                Image(systemName: "mappin.circle.fill")
                    .font(AppFont.footnote())
                    .foregroundStyle(AppColor.textSecondary)
                Text(prize.location)
                    .font(AppFont.footnote())
                    .foregroundStyle(AppColor.textSecondary)
            }

            HStack(alignment: .top, spacing: Spacing.s) {
                Image(systemName: "calendar")
                    .font(AppFont.footnote())
                    .foregroundStyle(AppColor.textSecondary)
                Text("Expires \(prize.expirationDate)")
                    .font(AppFont.footnote())
                    .foregroundStyle(AppColor.textSecondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
    }

    private var qrCodeSection: some View {
        VStack(alignment: .leading, spacing: Spacing.s) {
            Text("Show this QR code at the store")
                .font(AppFont.footnote(.semibold))
                .foregroundStyle(AppColor.textSecondary)

            RoundedRectangle(cornerRadius: Radius.control, style: .continuous)
                .fill(Color.white)
                .frame(height: 180)
                .overlay {
                    Text(prize.qrCodeData)
                        .font(AppFont.caption())
                        .multilineTextAlignment(.center)
                        .foregroundStyle(AppColor.textSecondary)
                }
                .overlay(
                    RoundedRectangle(cornerRadius: Radius.control, style: .continuous)
                        .stroke(AppColor.hairline, lineWidth: 1)
                )
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
    }
}

#Preview {
    PrizeDetailSheet(prize: .sample)
}
