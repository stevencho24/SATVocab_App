//
//  ReviewTabView.swift
//  SAT Vocab App
//
//  Review tab: dropdown per started week; per completed lesson, word buttons that show definition on tap.
//

import SwiftUI

struct ReviewTabView: View {
    @EnvironmentObject private var progress: UserProgress

    private let totalLessons = 175
    private var groups: [LessonGroup] {
        LessonGroup.allGroups(totalLessons: totalLessons)
    }

    /// Week indices (0-based) where at least one lesson has been completed. Omits review weeks (5, 10, 15, 20, 25).
    private var startedWeekIndices: [Int] {
        (0..<25).filter { weekIndex in
            let weekNumber = weekIndex + 1
            guard weekNumber % 5 != 0 else { return false }
            return progress.circlesCompleted > weekIndex * 7
        }
    }

    @State private var selectedWordDefinition: (word: String, definition: String, contextSentence: String?)? = nil

    var body: some View {
        NavigationStack {
            Group {
                if startedWeekIndices.isEmpty {
                    ContentUnavailableView(
                        "No lessons yet",
                        systemImage: "book.closed",
                        description: Text("Complete a lesson on the Home tab to see words here.")
                    )
                } else {
                    List {
                        ForEach(startedWeekIndices, id: \.self) { weekIndex in
                            DisclosureGroup {
                                weekContent(weekIndex: weekIndex)
                            } label: {
                                weekHeader(weekIndex: weekIndex)
                            }
                        }
                    }
                    .listStyle(.insetGrouped)
                    .listSectionSpacing(.compact)
                }
            }
            .background(AppColor.pageBackground)
            .navigationTitle("Review SAT Vocab")
            .navigationBarTitleDisplayMode(.inline)
            .sheet(item: Binding(
                get: { selectedWordDefinition.map { WordDefinitionItem(word: $0.word, definition: $0.definition, contextSentence: $0.contextSentence) } },
                set: { selectedWordDefinition = $0.map { ($0.word, $0.definition, $0.contextSentence) } }
            )) { item in
                wordDefinitionSheet(word: item.word, definition: item.definition, contextSentence: item.contextSentence)
            }
        }
    }

    private func weekHeader(weekIndex: Int) -> some View {
        let theme = WeekTheme.forWeek(weekIndex)
        return HStack(spacing: Spacing.s) {
            // Theme identity lives in a small leading swatch, not in the text color.
            RoundedRectangle(cornerRadius: Radius.chip, style: .continuous)
                .fill(theme.base)
                .frame(width: 12, height: 12)
            Text("Week \(weekIndex + 1)")
                .font(AppFont.headline())
                .foregroundStyle(AppColor.textPrimary)
            if weekIndex < groups.count {
                Text("·")
                    .foregroundStyle(AppColor.textSecondary)
                Text(groups[weekIndex].name)
                    .font(AppFont.footnote())
                    .foregroundStyle(AppColor.textSecondary)
                    .lineLimit(1)
            }
        }
        .padding(.vertical, Spacing.xs / 2)
    }

    @ViewBuilder
    private func weekContent(weekIndex: Int) -> some View {
        let start = weekIndex * 7
        let end = min(start + 7, progress.circlesCompleted)
        let theme = WeekTheme.forWeek(weekIndex)

        ForEach(start..<end, id: \.self) { lessonIndex in
            let dayInWeek = (lessonIndex % 7) + 1
            let dayKey = "Day \(lessonIndex + 1)"
            let words = VocabAndTimestampsLoader.wordsFromWordTimestamps(forDayKey: dayKey)
                ?? VocabAndTimestampsLoader.words(forDayKey: dayKey)
                ?? []

            Section {
                wordButtons(words: words, theme: theme)
            } header: {
                Text("Day \(dayInWeek)")
                    .font(AppFont.footnote(.semibold))
                    .foregroundStyle(AppColor.textPrimary)
            }
        }
    }

    private func wordButtons(words: [String], theme: WeekTheme) -> some View {
        FlowLayout(spacing: Spacing.s) {
            ForEach(words, id: \.self) { word in
                WordChip(word: word, theme: theme, state: .reached) {
                    let def = GlossaryLoader.definition(for: word) ?? "No definition available."
                    let context = GlossaryLoader.contextSentence(for: word)
                    selectedWordDefinition = (word, def, context)
                }
            }
        }
        .padding(.vertical, Spacing.xs)
    }

    private func wordDefinitionSheet(word: String, definition: String, contextSentence: String?) -> some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.m) {
                    Text(word)
                        .font(AppFont.title())
                        .foregroundStyle(AppColor.textPrimary)
                        .textSelection(.enabled)
                    Text("Definition:")
                        .font(AppFont.caption())
                        .foregroundStyle(AppColor.textSecondary)
                    Text(definition)
                        .font(AppFont.body())
                        .foregroundStyle(AppColor.textPrimary)
                        .textSelection(.enabled)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    if let sentence = contextSentence, !sentence.isEmpty {
                        Text("Example Sentence:")
                            .font(AppFont.caption())
                            .foregroundStyle(AppColor.textSecondary)
                            .padding(.top, Spacing.xs)
                        Text(sentence)
                            .font(AppFont.body())
                            .foregroundStyle(AppColor.textPrimary)
                            .textSelection(.enabled)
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
                    Button("Done") {
                        selectedWordDefinition = nil
                    }
                }
            }
        }
        .presentationDetents([.medium])
    }
}

/// Wraps (word, definition, optional context sentence) for sheet(item:) which requires Identifiable.
private struct WordDefinitionItem: Identifiable {
    let word: String
    let definition: String
    let contextSentence: String?
    var id: String { word }
}

/// Simple flow layout: items wrap to next line.
struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = arrange(subviews: subviews, in: proposal.width ?? .infinity)
        return CGSize(width: proposal.width ?? result.width, height: result.height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = arrange(subviews: subviews, in: bounds.width)
        for (index, subview) in subviews.enumerated() {
            guard index < result.positions.count else { break }
            subview.place(at: CGPoint(x: bounds.minX + result.positions[index].x, y: bounds.minY + result.positions[index].y), proposal: .unspecified)
        }
    }

    private func arrange(subviews: Subviews, in width: CGFloat) -> (positions: [CGPoint], width: CGFloat, height: CGFloat) {
        var positions: [CGPoint] = []
        var x: CGFloat = 0
        var y: CGFloat = 0
        var rowHeight: CGFloat = 0
        var maxX: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x + size.width > width, x > 0 {
                x = 0
                y += rowHeight + spacing
                rowHeight = 0
            }
            positions.append(CGPoint(x: x, y: y))
            rowHeight = max(rowHeight, size.height)
            x += size.width + spacing
            maxX = max(maxX, x - spacing)
        }

        return (positions, maxX, y + rowHeight)
    }
}

#Preview {
    ReviewTabView()
        .environmentObject(UserProgress())
}
