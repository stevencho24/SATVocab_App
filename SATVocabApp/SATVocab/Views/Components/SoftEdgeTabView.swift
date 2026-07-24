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
                    Text("\(daysToPrize) days to coupon")
                        .font(AppFont.caption(.semibold))
                        .foregroundStyle(AppColor.prizeDeep)
                        .padding(.horizontal, Spacing.s)
                        .padding(.vertical, Spacing.xs)
                        .background(AppColor.prizeTint, in: Capsule())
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
        .background(AppColor.brandTint, in: RoundedRectangle(cornerRadius: Radius.card, style: .continuous))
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
