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
    let innerColor: Color
    /// True for day 6–7 in any week or any day in a review week; shows pencil icon.
    var isReviewDay: Bool = false
    var onTap: () -> Void = {}

    private var circleSize: CGFloat { 52 }

    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 6) {
                ZStack {
                    // Outer ring (yellow/gold for current, otherwise none visible)
                    Circle()
                        .strokeBorder(
                            state == .current ? Color.yellow : Color.clear,
                            lineWidth: 4
                        )
                        .frame(width: circleSize + 8, height: circleSize + 8)

                    // Main circle (inner color from group, or gray for upcoming)
                    Circle()
                        .fill(fillColor)
                        .frame(width: circleSize, height: circleSize)

                    // Icon centered in circle (checkmark for completed, headphones otherwise)
                    Image(systemName: iconName)
                        .font(.system(size: 22))
                        .foregroundStyle(iconColor)
                }

                Text("Day \(dayInWeek)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .frame(minWidth: circleSize + 8)
        }
        .buttonStyle(.plain)
        .disabled(state == .upcoming)
    }
    
    private var fillColor: Color {
        switch state {
        case .completed: return innerColor.opacity(0.9)
        case .current: return innerColor
        case .upcoming: return Color.gray.opacity(0.4)
        }
    }
    
    private var iconName: String {
        if isReviewDay, state != .completed {
            return "pencil"
        }
        switch state {
        case .completed: return "checkmark"
        case .current, .upcoming: return "headphones"
        }
    }
    
    private var iconColor: Color {
        switch state {
        case .completed: return .white
        case .current: return .white
        case .upcoming: return .gray
        }
    }
}

#Preview {
    HStack(spacing: 20) {
        LessonCircleView(lessonIndex: 0, dayInWeek: 1, state: .completed, innerColor: .green)
        LessonCircleView(lessonIndex: 1, dayInWeek: 2, state: .current, innerColor: .green)
        LessonCircleView(lessonIndex: 2, dayInWeek: 3, state: .upcoming, innerColor: .green)
    }
    .padding()
}
