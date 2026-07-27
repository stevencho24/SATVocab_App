//
//  TopBarStatViews.swift
//  SAT Vocab App
//
//  Detail sheets opened from the interactive top-bar stats:
//   - weeks  → TopicLadderView    (progression ladder of all 25 topics)
//   - words  → WordsMasteredView  (every word the user has learned, tap for definition)
//   - streak → StreakCalendarSheet (calendar of their progress)
//

import SwiftUI

// MARK: - Topic progression ladder (weeks stat)

struct TopicLadderView: View {
    @ObservedObject var progress: UserProgress
    @Environment(\.dismiss) private var dismiss

    private let groups = LessonGroup.allGroups()
    private let nodeSize: CGFloat = 34

    private enum WeekStatus { case completed, current, upcoming }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(Array(groups.enumerated()), id: \.element.id) { index, group in
                        row(index: index, group: group)
                    }
                }
                .padding(.horizontal, Spacing.base)
                .padding(.vertical, Spacing.s)
            }
            .background(AppColor.pageBackground)
            .navigationTitle("Your progression")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }.fontWeight(.semibold)
                }
            }
        }
    }

    private func row(index: Int, group: LessonGroup) -> some View {
        let status = status(forWeek: index)
        let reached = index <= progress.currentWeek - 1
        return HStack(alignment: .center, spacing: Spacing.m) {
            // Ladder node with a continuous connector line running through it.
            ZStack {
                VStack(spacing: 0) {
                    Rectangle()
                        .fill(index == 0 ? Color.clear : (reached ? group.theme.base.opacity(0.35) : AppColor.mutedSurface))
                        .frame(width: 2)
                    Rectangle()
                        .fill(index == groups.count - 1 ? Color.clear : (index + 1 <= progress.currentWeek - 1 ? group.theme.base.opacity(0.35) : AppColor.mutedSurface))
                        .frame(width: 2)
                }
                node(theme: group.theme, status: status, number: index + 1)
            }
            .frame(width: nodeSize + 8)

            VStack(alignment: .leading, spacing: 2) {
                Text("Week \(index + 1)")
                    .font(AppFont.caption(.semibold))
                    .foregroundStyle(status == .upcoming ? AppColor.textTertiary : AppColor.textSecondary)
                Text(group.name)
                    .font(AppFont.headline())
                    .foregroundStyle(status == .upcoming ? AppColor.textTertiary : AppColor.textPrimary)
                    .lineLimit(2)
            }
            Spacer(minLength: 0)
        }
        .frame(minHeight: 64)
    }

    @ViewBuilder
    private func node(theme: WeekTheme, status: WeekStatus, number: Int) -> some View {
        ZStack {
            Circle()
                .fill(status == .upcoming ? AppColor.mutedSurface : theme.base)
                .frame(width: nodeSize, height: nodeSize)
                .shadow(color: status == .current ? .black.opacity(0.18) : .clear, radius: 4, y: 2)
            switch status {
            case .completed:
                Image(systemName: "checkmark")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(.white)
            case .current:
                Image(systemName: group(number: number).imageName)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(.white)
            case .upcoming:
                Text("\(number)")
                    .font(AppFont.footnote(.bold))
                    .foregroundStyle(AppColor.textTertiary)
            }
        }
    }

    private func group(number: Int) -> LessonGroup { groups[number - 1] }

    private func status(forWeek weekIndex: Int) -> WeekStatus {
        if progress.circlesCompleted >= (weekIndex + 1) * 7 { return .completed }
        if weekIndex + 1 == progress.currentWeek { return .current }
        if progress.circlesCompleted > weekIndex * 7 { return .current }
        return .upcoming
    }
}

// MARK: - Words mastered (words stat)

struct WordsMasteredView: View {
    @ObservedObject var progress: UserProgress
    @Environment(\.dismiss) private var dismiss
    @State private var selected: WordDef?

    private let groups = LessonGroup.allGroups()

    /// (weekIndex, words) for every completed lesson, grouped by week.
    private var wordsByWeek: [(week: Int, words: [String])] {
        var map: [Int: [String]] = [:]
        for lessonIndex in 0..<progress.circlesCompleted {
            let week = lessonIndex / 7
            let dayKey = "Day \(lessonIndex + 1)"
            let words = VocabAndTimestampsLoader.wordsFromWordTimestamps(forDayKey: dayKey)
                ?? VocabAndTimestampsLoader.words(forDayKey: dayKey)
                ?? []
            if !words.isEmpty { map[week, default: []].append(contentsOf: words) }
        }
        return map.keys.sorted().map { (week: $0, words: map[$0] ?? []) }
    }

    private var totalCount: Int { wordsByWeek.reduce(0) { $0 + $1.words.count } }

    var body: some View {
        NavigationStack {
            Group {
                if totalCount == 0 {
                    EmptyState(
                        title: "No words yet",
                        systemImage: "text.book.closed",
                        message: "Finish a lesson on the Home tab and the words you learn show up here."
                    )
                } else {
                    ScrollView {
                        VStack(alignment: .leading, spacing: Spacing.l) {
                            ForEach(wordsByWeek, id: \.week) { entry in
                                weekSection(entry.week, words: entry.words)
                            }
                        }
                        .padding(Spacing.base)
                    }
                }
            }
            .background(AppColor.pageBackground)
            .navigationTitle(totalCount > 0 ? "\(totalCount) words mastered" : "Your words")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }.fontWeight(.semibold)
                }
            }
            .sheet(item: $selected) { def in
                WordDefinitionSheet(def: def)
            }
        }
    }

    private func weekSection(_ weekIndex: Int, words: [String]) -> some View {
        let theme = WeekTheme.forWeek(weekIndex)
        return VStack(alignment: .leading, spacing: Spacing.s) {
            HStack(spacing: Spacing.s) {
                RoundedRectangle(cornerRadius: Radius.chip, style: .continuous)
                    .fill(theme.base)
                    .frame(width: 12, height: 12)
                Text("Week \(weekIndex + 1)")
                    .font(AppFont.headline())
                    .foregroundStyle(AppColor.textPrimary)
                if weekIndex < groups.count {
                    Text("· \(groups[weekIndex].name)")
                        .font(AppFont.footnote())
                        .foregroundStyle(AppColor.textSecondary)
                        .lineLimit(1)
                }
            }
            FlowLayout(spacing: Spacing.s) {
                ForEach(Array(words.enumerated()), id: \.offset) { _, word in
                    WordChip(word: word, theme: theme, state: .reached) {
                        selected = WordDef(
                            word: word,
                            definition: GlossaryLoader.definition(for: word) ?? "No definition available.",
                            context: GlossaryLoader.contextSentence(for: word)
                        )
                    }
                }
            }
        }
    }
}

/// (word, definition, optional example) for the definition sheet.
struct WordDef: Identifiable {
    var id: String { word }
    let word: String
    let definition: String
    let context: String?
}

struct WordDefinitionSheet: View {
    let def: WordDef
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.m) {
                    Text(def.word)
                        .font(AppFont.title())
                        .foregroundStyle(AppColor.textPrimary)
                        .textSelection(.enabled)
                    Text("Definition")
                        .font(AppFont.caption())
                        .foregroundStyle(AppColor.textSecondary)
                    Text(def.definition)
                        .font(AppFont.body())
                        .foregroundStyle(AppColor.textPrimary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    if let sentence = def.context, !sentence.isEmpty {
                        Text("Example")
                            .font(AppFont.caption())
                            .foregroundStyle(AppColor.textSecondary)
                            .padding(.top, Spacing.xs)
                        Text(sentence)
                            .font(AppFont.body())
                            .foregroundStyle(AppColor.textPrimary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
                .padding(Spacing.l)
            }
            .background(AppColor.pageBackground)
            .navigationTitle("Definition")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }.fontWeight(.semibold)
                }
            }
        }
        .presentationDetents([.medium])
    }
}

// MARK: - Streak calendar (streak stat)

struct StreakCalendarSheet: View {
    @ObservedObject var progress: UserProgress
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: Spacing.base) {
                    HStack(spacing: Spacing.s) {
                        Image(systemName: "flame.fill")
                            .font(AppFont.title())
                            .foregroundStyle(AppColor.streak)
                        VStack(alignment: .leading, spacing: 0) {
                            Text("\(progress.currentStreak)-day streak")
                                .font(AppFont.display())
                                .foregroundStyle(AppColor.textPrimary)
                            Text("Longest: \(progress.longestStreak) days")
                                .font(AppFont.footnote())
                                .foregroundStyle(AppColor.textSecondary)
                        }
                        Spacer()
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)

                    StreakCalendarView(
                        completedDays: progress.completedDays,
                        frozenDays: progress.frozenDays
                    )
                    .cardStyle()
                }
                .padding(Spacing.base)
            }
            .background(AppColor.pageBackground)
            .navigationTitle("Your streak")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }.fontWeight(.semibold)
                }
            }
        }
    }
}

// MARK: - Milestones (words stat)

struct MilestonesView: View {
    @ObservedObject var progress: UserProgress
    @Environment(\.dismiss) private var dismiss

    /// Word-count milestones toward the 1,000-word curriculum.
    static let all: [(words: Int, title: String)] = [
        (100, "First 100"),
        (250, "Quarter way"),
        (500, "Halfway there"),
        (750, "Home stretch"),
        (1000, "SAT Vocab Master"),
    ]
    static func reachedCount(words: Int) -> Int { all.filter { words >= $0.words }.count }

    private let goal = 1000

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.l) {
                    progressHeader
                    VStack(spacing: Spacing.m) {
                        ForEach(Array(Self.all.enumerated()), id: \.offset) { _, milestone in
                            milestoneRow(words: milestone.words, title: milestone.title)
                        }
                    }
                }
                .padding(Spacing.base)
            }
            .background(AppColor.pageBackground)
            .navigationTitle("Milestones")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }.fontWeight(.semibold)
                }
            }
        }
    }

    private var progressHeader: some View {
        let words = progress.wordsMastered
        return VStack(alignment: .leading, spacing: Spacing.s) {
            Text("\(words) / \(goal) words")
                .font(AppFont.display())
                .foregroundStyle(AppColor.textPrimary)
            ProgressView(value: Double(min(words, goal)), total: Double(goal))
                .tint(AppColor.brand)
            Text("\(Self.reachedCount(words: words)) of \(Self.all.count) milestones reached")
                .font(AppFont.footnote())
                .foregroundStyle(AppColor.textSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
    }

    private func milestoneRow(words: Int, title: String) -> some View {
        let reached = progress.wordsMastered >= words
        return HStack(spacing: Spacing.m) {
            Image(systemName: reached ? "trophy.fill" : "trophy")
                .font(.system(size: 22))
                .foregroundStyle(reached ? Palette.yellow600 : AppColor.textTertiary)
                .frame(width: 30)
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(AppFont.headline())
                    .foregroundStyle(reached ? AppColor.textPrimary : AppColor.textSecondary)
                Text("\(words) words")
                    .font(AppFont.footnote())
                    .foregroundStyle(AppColor.textSecondary)
            }
            Spacer()
            if reached {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 20))
                    .foregroundStyle(AppColor.successText)
            }
        }
        .cardStyle()
    }
}
