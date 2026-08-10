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
                if FeatureFlags.prizesEnabled, daysToPrize > 0 {
                    // Quiet green accent — plain text, no chip.
                    HStack(spacing: Spacing.xs) {
                        Image(systemName: "gift.fill")
                            .font(.system(size: 10))
                        Text("\(daysToPrize) days to coupon")
                            .font(AppFont.caption(.semibold))
                    }
                    .foregroundStyle(AppColor.brandDeep)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            if FeatureFlags.prizesEnabled {
                Button(action: onPrizeTap) {
                    HStack(spacing: Spacing.xs) {
                        Image(systemName: "gift.fill")
                        Text("Prize")
                    }
                }
                .buttonStyle(PillButtonStyle())
            }
        }
        .padding(Spacing.base)
        // White card, gently lifted off the grey page (green stays as accents).
        // No outer margin — the scroll content padding aligns it with the cards.
        .background(AppColor.cardBackground, in: RoundedRectangle(cornerRadius: Radius.card, style: .continuous))
        .elevation(.raised)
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
