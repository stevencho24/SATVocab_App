//
//  PrizeInfo.swift
//  SAT Vocab App
//
//  Slide-up prize details: QR code, cafe name, discount, location, expiration, coupon image.
//

import Foundation

struct PrizeInfo {
    var storeName: String
    var discountAmount: String
    var location: String
    var expirationDate: String
    var qrCodeData: String
    var couponImageName: String?
    
    static let sample = PrizeInfo(
        storeName: "Corner Cafe",
        discountAmount: "15% off",
        location: "123 Main St",
        expirationDate: "2026-03-31",
        qrCodeData: "COUPON-7DAY-15",
        couponImageName: nil
    )
}

/// Earned prize entry (prize + date earned) for Prizes tab.
struct EarnedPrizeEntry: Identifiable {
    let id: String
    let prize: PrizeInfo
    let dateEarned: String
}
