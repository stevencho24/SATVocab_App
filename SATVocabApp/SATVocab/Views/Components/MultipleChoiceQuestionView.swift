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
    let themeColor: SwiftUI.Color
    var onAnswer: (Bool) -> Void

    @State private var selectedIndex: Int? = nil
    @State private var showingFeedback = false
    @State private var isCorrect = false
    @State private var pulseScale: CGFloat = 1.0

    private let labels = ["A", "B", "C", "D"]

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text(question)
                .font(.title3.weight(.semibold))
                .foregroundStyle(.primary)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)

            VStack(spacing: 12) {
                ForEach(Array(choices.enumerated()), id: \.offset) { index, choice in
                    choiceButton(index: index, choice: choice)
                }
            }

            if showingFeedback {
                feedbackView
                    .transition(.opacity.animation(.easeIn(duration: 0.2)))
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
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
            HStack(alignment: .center, spacing: 12) {
                Text(labels[index])
                    .font(.headline.weight(.semibold))
                    .foregroundStyle(state.labelColor)
                    .frame(width: 28, height: 28)
                    .background(Circle().fill(state.labelBgColor))
                Text(choice)
                    .font(.body)
                    .foregroundStyle(.primary)
                    .multilineTextAlignment(.leading)
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(state.bgColor)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(state.borderColor, lineWidth: state.borderWidth)
                    )
            )
            .scaleEffect(isSelected ? pulseScale : 1.0)
        }
        .buttonStyle(.plain)
        .disabled(selectedIndex != nil)
    }

    private func buttonState(for index: Int) -> (labelColor: Color, labelBgColor: Color, bgColor: Color, borderColor: Color, borderWidth: CGFloat) {
        guard showingFeedback, let sel = selectedIndex else {
            return (themeColor, themeColor.opacity(0.2), Color(.secondarySystemGroupedBackground), .clear, 0)
        }
        let correct = (index == correctIndex)
        let wrongSelected = (index == sel && !isCorrect)
        if correct {
            return (.white, Color.green, Color.green.opacity(0.15), Color.green, 2)
        }
        if wrongSelected {
            return (.white, Color.red, Color.red.opacity(0.15), Color.red, 2)
        }
        return (themeColor, themeColor.opacity(0.2), Color(.secondarySystemGroupedBackground), .clear, 0)
    }

    @ViewBuilder
    private var feedbackView: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Image(systemName: isCorrect ? "checkmark.circle.fill" : "xmark.circle.fill")
                    .font(.title2)
                    .foregroundStyle(isCorrect ? Color.green : Color.red)
                Text(isCorrect ? "Correct!" : "Incorrect")
                    .font(.headline)
                    .foregroundStyle(isCorrect ? Color.green : Color.red)
            }

            if let w = word, !w.isEmpty {
                VStack(alignment: .leading, spacing: 4) {
                    Text(w)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(themeColor)
                    Text(definition)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(
                    RoundedRectangle(cornerRadius: 10)
                        .fill(themeColor.opacity(0.1))
                )
            } else {
                Text(definition)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(
                        RoundedRectangle(cornerRadius: 10)
                            .fill(themeColor.opacity(0.1))
                    )
            }

            Button {
                showingFeedback = false
                selectedIndex = nil
                onAnswer(isCorrect)
            } label: {
                Text("Continue")
                    .font(.headline)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(themeColor)
                    )
            }
            .padding(.top, 8)
        }
        .padding(.top, 8)
    }
}
