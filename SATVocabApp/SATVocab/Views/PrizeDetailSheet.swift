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
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    if let imageName = prize.couponImageName {
                        Image(systemName: imageName)
                            .font(.system(size: 80))
                            .frame(maxWidth: .infinity)
                            .padding()
                    }
                    
                    Text(prize.storeName)
                        .font(.title2.weight(.bold))
                    Text("Discount: \(prize.discountAmount)")
                        .font(.headline)
                        .foregroundStyle(.green)
                    Text("Location: \(prize.location)")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Text("Expires: \(prize.expirationDate)")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    
                    Text("Show this QR code at the store")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.white)
                        .frame(height: 160)
                        .overlay {
                            Text(prize.qrCodeData)
                                .font(.caption2)
                                .multilineTextAlignment(.center)
                        }
                        .padding(.vertical, 8)
                }
                .padding(24)
            }
            .background(Color(UIColor.systemGroupedBackground))
            .navigationTitle("7-Day Streak Prize")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}

#Preview {
    PrizeDetailSheet(prize: .sample)
}
