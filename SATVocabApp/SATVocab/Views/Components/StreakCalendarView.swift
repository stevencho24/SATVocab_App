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
    var accentColor: Color = .orange
    /// Compact: smaller cells, no paging chevrons (share-card / embedded use).
    var compact: Bool = false

    @State private var displayedMonth: Date

    private let calendar = Calendar.current

    init(completedDays: Set<Date>, frozenDays: Set<Date> = [], accentColor: Color = .orange, compact: Bool = false, initialMonth: Date = Date()) {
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
                        .font(.subheadline.weight(.semibold))
                }
                .buttonStyle(.plain)
                .foregroundStyle(accentColor)
            }
            Spacer()
            Text(displayedMonth.formatted(.dateTime.month(.wide).year()))
                .font(compact ? .footnote.weight(.bold) : .headline)
            Spacer()
            if !compact {
                Button { page(by: 1) } label: {
                    Image(systemName: "chevron.right")
                        .font(.subheadline.weight(.semibold))
                }
                .buttonStyle(.plain)
                .foregroundStyle(accentColor)
            }
        }
        .padding(.horizontal, compact ? 0 : 6)
    }

    private var weekdayRow: some View {
        HStack(spacing: 0) {
            ForEach(calendar.veryShortStandaloneWeekdaySymbols.indices, id: \.self) { i in
                Text(calendar.veryShortStandaloneWeekdaySymbols[i])
                    .font(compact ? .system(size: 9, weight: .semibold) : .caption2.weight(.semibold))
                    .foregroundStyle(.secondary)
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
                    .font(.system(size: compact ? 11 : 16, weight: .bold))
                    .foregroundStyle(.white)
            } else if frozenDays.contains(day) {
                Circle().fill(.cyan.opacity(0.85))
                Image(systemName: "snowflake")
                    .font(.system(size: compact ? 11 : 15, weight: .bold))
                    .foregroundStyle(.white)
            } else {
                Text("\(calendar.component(.day, from: day))")
                    .font(compact ? .system(size: 10, weight: .medium) : .footnote.weight(.medium))
                    .foregroundStyle(isFuture ? .tertiary : .secondary)
            }
            if isToday {
                Circle().strokeBorder(accentColor, lineWidth: compact ? 1.5 : 2)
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
