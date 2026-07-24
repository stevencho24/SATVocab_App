//
//  StreakCalendarView.swift
//  SAT Vocab App
//
//  Semi-Duolingo streak calendar: month grid with a flame on each completed
//  day, a ring on today, and month paging. Driven by UserProgress.completedDays
//  (start-of-day dates). `compact` renders a smaller, non-paging grid for the
//  monthly-recap share card.
//

import SwiftUI

struct StreakCalendarView: View {
    /// Start-of-day dates with at least one completed lesson.
    let completedDays: Set<Date>
    /// Missed days covered by a streak freeze (❄️ cell).
    let frozenDays: Set<Date>
    var accentColor: Color = AppColor.streak
    /// Compact: smaller cells, no paging chevrons (share-card / embedded use).
    var compact: Bool = false

    @State private var displayedMonth: Date

    private let calendar = Calendar.current

    init(completedDays: Set<Date>, frozenDays: Set<Date> = [], accentColor: Color = AppColor.streak, compact: Bool = false, initialMonth: Date = Date()) {
        self.completedDays = completedDays
        self.frozenDays = frozenDays
        self.accentColor = accentColor
        self.compact = compact
        let comps = Calendar.current.dateComponents([.year, .month], from: initialMonth)
        self._displayedMonth = State(initialValue: Calendar.current.date(from: comps) ?? initialMonth)
    }

    private var cellSize: CGFloat { compact ? 26 : 38 }

    var body: some View {
        VStack(spacing: compact ? 6 : 10) {
            header
            weekdayRow
            dayGrid
        }
    }

    private var header: some View {
        HStack {
            if !compact {
                Button { page(by: -1) } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 16, weight: .semibold))
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .foregroundStyle(AppColor.streakDeep)
            }
            Spacer()
            Text(displayedMonth.formatted(.dateTime.month(.wide).year()))
                .font(compact ? AppFont.footnote(.bold) : AppFont.headline())
                .foregroundStyle(AppColor.textPrimary)
            Spacer()
            if !compact {
                Button { page(by: 1) } label: {
                    Image(systemName: "chevron.right")
                        .font(.system(size: 16, weight: .semibold))
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .foregroundStyle(AppColor.streakDeep)
            }
        }
        .padding(.horizontal, compact ? 0 : Spacing.xs)
    }

    private var weekdayRow: some View {
        HStack(spacing: 0) {
            ForEach(calendar.veryShortStandaloneWeekdaySymbols.indices, id: \.self) { i in
                Text(calendar.veryShortStandaloneWeekdaySymbols[i])
                    .font(compact ? .system(size: 9, weight: .semibold) : AppFont.caption(.semibold))
                    .foregroundStyle(AppColor.textSecondary)
                    .frame(maxWidth: .infinity)
            }
        }
    }

    private var dayGrid: some View {
        let days = monthDays()
        return LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 0), count: 7),
                         spacing: compact ? 3 : 6) {
            ForEach(days.indices, id: \.self) { i in
                if let day = days[i] {
                    dayCell(day)
                } else {
                    Color.clear.frame(height: cellSize)
                }
            }
        }
    }

    @ViewBuilder
    private func dayCell(_ day: Date) -> some View {
        let isCompleted = completedDays.contains(day)
        let isToday = calendar.isDateInToday(day)
        let isFuture = day > Date()
        ZStack {
            if isCompleted {
                Circle().fill(accentColor)
                Image(systemName: "flame.fill")
                    .font(.system(size: compact ? 12 : 16, weight: .bold))
                    .foregroundStyle(.white)
            } else if frozenDays.contains(day) {
                Circle().fill(AppColor.freeze)
                Image(systemName: "snowflake")
                    .font(.system(size: compact ? 12 : 16, weight: .bold))
                    .foregroundStyle(.white)
            } else {
                Text("\(calendar.component(.day, from: day))")
                    .font(compact ? .system(size: 10, weight: .medium) : AppFont.footnote(.medium))
                    .foregroundStyle(isFuture ? AppColor.textTertiary : AppColor.textSecondary)
            }
            // Today ring uses a neutral dark stroke so it stays visible even on a
            // filled (completed) cell (COLOR-12).
            if isToday {
                Circle().strokeBorder(AppColor.textPrimary, lineWidth: compact ? 1.5 : 2)
            }
        }
        .frame(width: cellSize, height: cellSize)
        .frame(maxWidth: .infinity)
    }

    /// Days of the displayed month, nil-padded at the front to align weekday columns.
    private func monthDays() -> [Date?] {
        guard let range = calendar.range(of: .day, in: .month, for: displayedMonth),
              let first = calendar.date(from: calendar.dateComponents([.year, .month], from: displayedMonth))
        else { return [] }
        let leadingBlanks = (calendar.component(.weekday, from: first) - calendar.firstWeekday + 7) % 7
        var cells: [Date?] = Array(repeating: nil, count: leadingBlanks)
        for offset in 0..<range.count {
            cells.append(calendar.date(byAdding: .day, value: offset, to: first))
        }
        return cells
    }

    private func page(by months: Int) {
        if let next = calendar.date(byAdding: .month, value: months, to: displayedMonth) {
            displayedMonth = next
        }
    }
}

#Preview {
    let cal = Calendar.current
    let today = cal.startOfDay(for: Date())
    let sample = Set((0..<20).compactMap { cal.date(byAdding: .day, value: -$0, to: today) }
        .filter { _ in Bool.random() })
    return StreakCalendarView(completedDays: sample)
        .padding()
}
