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

    /// Placeholder earned prizes for layout; replace with real data when earned.
    private var earnedPrizes: [EarnedPrizeEntry] {
        [] // Add progress.earnedPrizes when implemented
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    // Next Prize — one block, centered at top
                    Section {
                        VStack(spacing: 8) {
                            nextPrizeBlock(prize: progress.nextPrize)
                            Text("\(progress.daysToCoupon) days to coupon")
                                .font(.subheadline)
                                .foregroundStyle(.orange)
                        }
                        .frame(maxWidth: .infinity)
                    } header: {
                        Text("Next Prize")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                    }

                    // Earned Prizes — grid in two columns
                    Section {
                        if earnedPrizes.isEmpty {
                            Text("No prizes earned yet. Complete a 7-day streak to earn your first prize!")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 20)
                        } else {
                            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                                ForEach(earnedPrizes) { entry in
                                    earnedPrizeBlock(entry: entry)
                                }
                            }
                        }
                    } header: {
                        Text("Earned Prizes")
                            .font(.headline)
                    }
                }
                .padding(20)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Prizes")
            .navigationBarTitleDisplayMode(.inline)
            .overlay {
                if let prize = qrPopupPrize {
                    qrPopupOverlay(prize: prize)
                }
            }
        }
    }

    private func nextPrizeBlock(prize: PrizeInfo) -> some View {
        VStack(spacing: 12) {
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(.tertiarySystemFill))
                .frame(height: 120)
                .overlay {
                    Image(systemName: "gift.fill")
                        .font(.system(size: 44))
                        .foregroundStyle(.secondary)
                }
            Text(prize.storeName)
                .font(.headline)
            Text("Discount: \(prize.discountAmount)")
                .font(.subheadline)
                .foregroundStyle(.green)
            Text("Expires: \(prize.expirationDate)")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.secondarySystemGroupedBackground))
        )
        .frame(maxWidth: 320)
    }

    private func earnedPrizeBlock(entry: EarnedPrizeEntry) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            RoundedRectangle(cornerRadius: 10)
                .fill(Color(.tertiarySystemFill))
                .frame(height: 80)
                .overlay {
                    Image(systemName: "ticket.fill")
                        .font(.title)
                        .foregroundStyle(.secondary)
                }
            Text(entry.prize.storeName)
                .font(.subheadline.weight(.semibold))
            Text("Earned: \(entry.dateEarned)")
                .font(.caption2)
                .foregroundStyle(.secondary)
            Text("Expires: \(entry.prize.expirationDate)")
                .font(.caption2)
                .foregroundStyle(.secondary)
            Button {
                qrPopupPrize = entry.prize
            } label: {
                Text("For discount, show store this QR code!")
                    .font(.caption)
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(.secondarySystemGroupedBackground))
        )
    }

    private func qrPopupOverlay(prize: PrizeInfo) -> some View {
        ZStack {
            Color.black.opacity(0.4)
                .ignoresSafeArea()
                .onTapGesture { qrPopupPrize = nil }
            VStack(spacing: 16) {
                Text("Show this QR code at the store")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.white)
                    .frame(width: 160, height: 160)
                    .overlay {
                        Text(prize.qrCodeData)
                            .font(.caption2)
                            .multilineTextAlignment(.center)
                    }
                Button("Done") {
                    qrPopupPrize = nil
                }
                .buttonStyle(.borderedProminent)
            }
            .padding(24)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color(.systemBackground))
            )
        }
    }
}

#Preview {
    PrizesTabView()
        .environmentObject(UserProgress())
}
