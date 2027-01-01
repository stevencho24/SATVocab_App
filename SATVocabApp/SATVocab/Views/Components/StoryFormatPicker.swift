//
//  StoryFormatPicker.swift
//  SAT Vocab App
//
//  Story mode UI: the two-way switch on the lesson screen, and the one-time card
//  that introduces the feature and asks for a first choice. Both options get equal
//  weight so the test measures what students like, not what the screen suggests.
//

import SwiftUI

/// Two-way switch shown under the lesson title.
struct StoryFormatPicker: View {
    let selection: StoryFormat
    let theme: WeekTheme
    let onSelect: (StoryFormat) -> Void

    var body: some View {
        HStack(spacing: Spacing.xs) {
            ForEach(StoryFormat.allCases) { format in
                let isSelected = format == selection
                Button { onSelect(format) } label: {
                    Label(format.title, systemImage: format.systemImage)
                        .font(AppFont.footnote(.semibold))
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                        .foregroundStyle(isSelected ? AppColor.textOnColor : AppColor.textSecondary)
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .background(isSelected ? theme.base : .clear,
                                    in: RoundedRectangle(cornerRadius: Radius.chip, style: .continuous))
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("storyFormat.\(format.rawValue)")
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
        .padding(Spacing.xs)
        .background(AppColor.fill, in: RoundedRectangle(cornerRadius: Radius.control, style: .continuous))
    }
}

/// Shown once, the first time a student opens a lesson that has both formats.
struct StoryModeIntroSheet: View {
    let theme: WeekTheme
    let onChoose: (StoryFormat) -> Void

    var body: some View {
        ScrollView {
            VStack(spacing: Spacing.l) {
                HeroIcon(systemName: "headphones", size: HeroIconSize.screen,
                         color: theme.deep, circleFill: theme.tint)
                VStack(spacing: Spacing.s) {
                    Text("New: pick your story")
                        .font(AppFont.title())
                        .foregroundStyle(AppColor.textPrimary)
                    Text("Same 10 words, two ways to hear them. Try both today, then use the one you like. You can switch any time.")
                        .font(AppFont.body())
                        .foregroundStyle(AppColor.textSecondary)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                }
                VStack(spacing: Spacing.m) {
                    ForEach(StoryFormat.allCases) { format in
                        Button { onChoose(format) } label: { card(format) }
                            .buttonStyle(.plain)
                            .accessibilityIdentifier("storyIntro.\(format.rawValue)")
                    }
                }
            }
            .padding(Spacing.l)
            .padding(.top, Spacing.s)
        }
        .scrollBounceBehavior(.basedOnSize)
        .background(AppColor.pageBackground)
        .interactiveDismissDisabled()
    }

    private func card(_ format: StoryFormat) -> some View {
        HStack(spacing: Spacing.base) {
            Image(systemName: format.systemImage)
                .font(AppFont.title())
                .foregroundStyle(theme.deep)
                .frame(width: 36)
            VStack(alignment: .leading, spacing: Spacing.xs) {
                Text(format.title)
                    .font(AppFont.headline(.bold))
                    .foregroundStyle(AppColor.textPrimary)
                Text(format.blurb)
                    .font(AppFont.footnote())
                    .foregroundStyle(AppColor.textSecondary)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
            Image(systemName: "chevron.right")
                .font(AppFont.footnote(.semibold))
                .foregroundStyle(AppColor.textTertiary)
        }
        .padding(Spacing.base)
        .frame(maxWidth: .infinity)
        .background(AppColor.cardBackground, in: RoundedRectangle(cornerRadius: Radius.card, style: .continuous))
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}
