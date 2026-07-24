//
//  MultipleChoiceQuestionView.swift
//  SAT Vocab App
//
//  Reusable template: one question and four choices. Takes question text and choices; handles correct/incorrect feedback.
//

import SwiftUI
import AudioToolbox

struct MultipleChoiceQuestionView: View {
    let question: String
    let choices: [String]
    let correctIndex: Int
    let definition: String
    let word: String?
    let theme: WeekTheme
    var onAnswer: (Bool) -> Void

    @State private var selectedIndex: Int? = nil
    @State private var showingFeedback = false
    @State private var isCorrect = false
    @State private var pulseScale: CGFloat = 1.0

    private let labels = ["A", "B", "C", "D"]

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.base) {
            Text(question)
                .font(AppFont.headline())
                .foregroundStyle(AppColor.textPrimary)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)

            VStack(spacing: Spacing.m) {
                ForEach(Array(choices.enumerated()), id: \.offset) { index, choice in
                    choiceButton(index: index, choice: choice)
                }
            }

            if showingFeedback {
                feedbackView
                    .transition(.opacity.animation(.easeIn(duration: 0.2)))
            }
        }
        .padding(.horizontal, Spacing.base)
        .padding(.vertical, Spacing.base)
    }

    @ViewBuilder
    private func choiceButton(index: Int, choice: String) -> some View {
        let state = buttonState(for: index)
        let isSelected = selectedIndex == index
        Button {
            guard selectedIndex == nil else { return }
            selectedIndex = index
            isCorrect = (index == correctIndex)
            if isCorrect {
                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                AudioServicesPlaySystemSound(1113)  // success

            } else {
                UIImpactFeedbackGenerator(style: .soft).impactOccurred()
            }
            withAnimation(.easeIn(duration: 0.18)) {
                showingFeedback = true
            }
            withAnimation(.easeInOut(duration: 0.12)) {
                pulseScale = 1.06
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) {
                withAnimation(.easeOut(duration: 0.15)) {
                    pulseScale = 1.0
                }
            }
        } label: {
            HStack(alignment: .center, spacing: Spacing.m) {
                Text(labels[index])
                    .font(AppFont.headline())
                    .foregroundStyle(state.labelColor)
                    .frame(width: 28, height: 28)
                    .background(Circle().fill(state.labelBgColor))
                Text(choice)
                    .font(AppFont.body())
                    .foregroundStyle(state.choiceTextColor)
                    .multilineTextAlignment(.leading)
                Spacer(minLength: 0)
            }
            .padding(.horizontal, Spacing.base)
            .padding(.vertical, Spacing.m)
            .background(
                RoundedRectangle(cornerRadius: Radius.control, style: .continuous)
                    .fill(state.bgColor)
            )
            .opacity(state.opacity)
            .scaleEffect(isSelected ? pulseScale : 1.0)
        }
        .buttonStyle(.plain)
        .disabled(selectedIndex != nil)
    }

    private func buttonState(for index: Int) -> (labelColor: Color, labelBgColor: Color, bgColor: Color, choiceTextColor: Color, opacity: Double) {
        // Default (unanswered): theme-deep letter on a theme-tint circle, card surface.
        let defaultState: (labelColor: Color, labelBgColor: Color, bgColor: Color, choiceTextColor: Color, opacity: Double) =
            (theme.deep, theme.tint, AppColor.cardBackground, AppColor.textPrimary, 1.0)
        guard showingFeedback, let sel = selectedIndex else {
            return defaultState
        }
        let correct = (index == correctIndex)
        let wrongSelected = (index == sel && !isCorrect)
        if correct {
            // Correct choice: success tint fill + success text (icon still carries it).
            return (AppColor.successText, AppColor.successTint, AppColor.successTint, AppColor.successText, 1.0)
        }
        if wrongSelected {
            return (AppColor.dangerText, AppColor.dangerTint, AppColor.dangerTint, AppColor.dangerText, 1.0)
        }
        // Non-selected choices after answering: de-emphasized.
        return (AppColor.textTertiary, AppColor.fill, AppColor.cardBackground, AppColor.textTertiary, 0.4)
    }

    @ViewBuilder
    private var feedbackView: some View {
        VStack(alignment: .leading, spacing: Spacing.m) {
            HStack(spacing: Spacing.s) {
                Image(systemName: isCorrect ? "checkmark.circle.fill" : "xmark.circle.fill")
                    .font(AppFont.title())
                    .foregroundStyle(isCorrect ? AppColor.successText : AppColor.dangerText)
                Text(isCorrect ? "Correct!" : "Incorrect")
                    .font(AppFont.headline())
                    .foregroundStyle(isCorrect ? AppColor.successText : AppColor.dangerText)
            }

            definitionBox

            Button {
                showingFeedback = false
                selectedIndex = nil
                onAnswer(isCorrect)
            } label: {
                Text("Continue")
            }
            .buttonStyle(PrimaryButtonStyle(fill: theme.base))
            .padding(.top, Spacing.s)
        }
        .padding(.top, Spacing.s)
    }

    /// Definition callout, identical whether or not a word is present. Labels are
    /// quieter than the content they describe (HIER-11).
    @ViewBuilder
    private var definitionBox: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            if let w = word, !w.isEmpty {
                Text(w)
                    .font(AppFont.caption())
                    .foregroundStyle(AppColor.textSecondary)
            }
            Text(definition)
                .font(AppFont.body())
                .foregroundStyle(AppColor.textPrimary)
        }
        .padding(Spacing.m)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: Radius.control, style: .continuous)
                .fill(theme.tint)
        )
    }
}
