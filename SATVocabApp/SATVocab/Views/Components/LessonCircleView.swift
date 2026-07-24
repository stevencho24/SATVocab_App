//
//  LessonCircleView.swift
//  SAT Vocab App
//
//  One circle = one day. States: completed (green check on top), to do (gray), current (yellow/golden outline).
//  Same inner circle color per group.
//

import SwiftUI

enum LessonCircleState {
    case completed
    case current
    case upcoming
}

struct LessonCircleView: View {
    let lessonIndex: Int
    /// Day within the week (1–7), shown below the circle.
    let dayInWeek: Int
    let state: LessonCircleState
    let theme: WeekTheme
    /// True for day 6–7 in any week or any day in a review week; shows pencil icon.
    var isReviewDay: Bool = false
    var onTap: () -> Void = {}

    private var circleSize: CGFloat { 52 }

    var body: some View {
        Button(action: onTap) {
            VStack(spacing: Spacing.s) {
                ZStack {
                    // Main circle: completed = light tint, current = saturated base,
                    // upcoming = neutral grey (distinct fills + distinct icons, COLOR-12).
                    Circle()
                        .fill(fillColor)
                        .frame(width: circleSize, height: circleSize)

                    // Inner white ring marks the current lesson (no off-brand yellow).
                    if state == .current {
                        Circle()
                            .strokeBorder(.white.opacity(0.9), lineWidth: 3)
                            .frame(width: circleSize - 10, height: circleSize - 10)
                    }

                    Image(systemName: iconName)
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundStyle(iconColor)
                }
                .frame(width: circleSize + 8, height: circleSize + 8)
                // Only the current lesson floats (DEPTH-4 / HIER-1).
                .shadow(color: state == .current ? .black.opacity(0.18) : .clear, radius: 4, y: 2)

                Text("Day \(dayInWeek)")
                    .font(AppFont.caption())
                    .foregroundStyle(state == .upcoming ? AppColor.textTertiary : AppColor.textSecondary)
            }
            .frame(minWidth: circleSize + 8)
        }
        .buttonStyle(.plain)
        .disabled(state == .upcoming)
    }

    private var fillColor: Color {
        switch state {
        case .completed: return theme.light
        case .current: return theme.base
        case .upcoming: return AppColor.mutedSurface
        }
    }

    private var iconName: String {
        switch state {
        case .completed: return "checkmark"
        case .current: return isReviewDay ? "pencil" : "headphones"
        case .upcoming: return "lock.fill"
        }
    }

    private var iconColor: Color {
        switch state {
        case .completed: return theme.deep
        case .current: return .white
        case .upcoming: return AppColor.textTertiary
        }
    }
}

#Preview {
    HStack(spacing: 20) {
        LessonCircleView(lessonIndex: 0, dayInWeek: 1, state: .completed, theme: .green)
        LessonCircleView(lessonIndex: 1, dayInWeek: 2, state: .current, theme: .green)
        LessonCircleView(lessonIndex: 2, dayInWeek: 3, state: .upcoming, theme: .green)
    }
    .padding()
}
