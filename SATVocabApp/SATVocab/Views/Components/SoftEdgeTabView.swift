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
        HStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Week \(currentWeek)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text(currentTopic)
                    .font(.subheadline.weight(.semibold))
                if daysToPrize > 0 {
                    Text("\(daysToPrize) days to coupon")
                        .font(.caption)
                        .foregroundStyle(.orange)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.leading, 16)
            
            Button(action: onPrizeTap) {
                HStack(spacing: 6) {
                    Image(systemName: "gift.fill")
                        .font(.title3)
                    Text("Prize")
                        .font(.subheadline.weight(.medium))
                }
                .foregroundStyle(.white)
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
            }
            .padding(.trailing, 12)
        }
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.green)
        )
        .padding(.horizontal, 16)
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
