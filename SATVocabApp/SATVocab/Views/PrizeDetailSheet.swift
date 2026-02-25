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
    @Environment(\.dismiss) private var dismiss

    private let cornerRadius: CGFloat = 14
    private let horizontalPadding: CGFloat = 20

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    if let days = daysToCoupon {
                        countdownBanner(days: days)
                    }

                    if let imageName = prize.couponImageName {
                        couponImageSection(systemName: imageName)
                    }

                    storeInfoSection
                    qrCodeSection
                }
                .padding(horizontalPadding)
                .padding(.vertical, 20)
            }
            .background(Color(UIColor.systemGroupedBackground))
            .navigationTitle("7-Day Streak Prize")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .fontWeight(.semibold)
                }
            }
        }
    }

    private func countdownBanner(days: Int) -> some View {
        HStack(spacing: 8) {
            Image(systemName: "clock.badge.checkmark")
                .font(.title3)
            Text("\(days) days to coupon")
                .font(.subheadline.weight(.semibold))
        }
        .foregroundStyle(.white)
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: cornerRadius)
                .fill(Color.orange)
        )
    }

    private func couponImageSection(systemName: String) -> some View {
        Image(systemName: systemName)
            .font(.system(size: 72))
            .foregroundStyle(.secondary)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 24)
            .background(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(Color(UIColor.secondarySystemGroupedBackground))
            )
    }

    private var storeInfoSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(prize.storeName)
                .font(.title2.weight(.bold))
                .foregroundStyle(.primary)

            Label(prize.discountAmount, systemImage: "tag.fill")
                .font(.headline)
                .foregroundStyle(.green)

            HStack(alignment: .top, spacing: 6) {
                Image(systemName: "mappin.circle.fill")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Text(prize.location)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            HStack(alignment: .top, spacing: 6) {
                Image(systemName: "calendar")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Text("Expires \(prize.expirationDate)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: cornerRadius)
                .fill(Color(UIColor.secondarySystemGroupedBackground))
        )
    }

    private var qrCodeSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Show this QR code at the store")
                .font(.subheadline.weight(.medium))
                .foregroundStyle(.secondary)

            RoundedRectangle(cornerRadius: 12)
                .fill(Color.white)
                .frame(height: 180)
                .overlay {
                    Text(prize.qrCodeData)
                        .font(.caption)
                        .multilineTextAlignment(.center)
                        .foregroundStyle(.secondary)
                }
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color(UIColor.separator), lineWidth: 1)
                )
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: cornerRadius)
                .fill(Color(UIColor.secondarySystemGroupedBackground))
        )
    }
}

#Preview {
    PrizeDetailSheet(prize: .sample)
}
