//
//  SoftEdgeTabView.swift
//  SAT Vocab App
//
//  Rounded edge bar: current to-do topic, nth week, next prize. Right portion tappable → prize sheet.
//

import SwiftUI

struct SoftEdgeTabView: View {
    let currentWeek: Int
    let currentTopic: String
    let daysToPrize: Int
    var onPrizeTap: () -> Void = {}
    
    var body: some View {
        HStack(spacing: Spacing.m) {
            VStack(alignment: .leading, spacing: Spacing.xs) {
                Text("Week \(currentWeek)")
                    .font(AppFont.caption())
                    .foregroundStyle(AppColor.textSecondary)
                Text(currentTopic)
                    .font(AppFont.headline())
                    .foregroundStyle(AppColor.textPrimary)
                if daysToPrize > 0 {
                    // Coherent with the green banner (the clashing purple chip is gone):
                    // a soft translucent chip with a gift glyph.
                    HStack(spacing: Spacing.xs) {
                        Image(systemName: "gift.fill")
                            .font(.system(size: 9))
                        Text("\(daysToPrize) days to coupon")
                            .font(AppFont.caption(.semibold))
                    }
                    .foregroundStyle(AppColor.brandDeep)
                    .padding(.horizontal, Spacing.s)
                    .padding(.vertical, 3)
                    .background(.white.opacity(0.55), in: Capsule())
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            Button(action: onPrizeTap) {
                HStack(spacing: Spacing.xs) {
                    Image(systemName: "gift.fill")
                    Text("Prize")
                }
            }
            .buttonStyle(PillButtonStyle())
        }
        .padding(Spacing.base)
        // Soft diagonal gradient + a gentle lift so the banner reads as an
        // intentional raised card rather than a flat block floating on grey.
        .background(
            LinearGradient(
                colors: [AppColor.brandLight, AppColor.brandTint],
                startPoint: .topLeading, endPoint: .bottomTrailing
            ),
            in: RoundedRectangle(cornerRadius: Radius.card, style: .continuous)
        )
        .elevation(.raised)
        .padding(.horizontal, Spacing.base)
    }
}

#Preview {
    SoftEdgeTabView(
        currentWeek: 4,
        currentTopic: "New words + review",
        daysToPrize: 3
    )
    .previewLayout(.sizeThatFits)
}
