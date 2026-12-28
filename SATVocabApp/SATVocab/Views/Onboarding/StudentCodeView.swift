//
//  StudentCodeView.swift
//  SAT Vocab App
//
//  One-time screen: the student types the code their teacher gave them (P01–P19).
//  Shown after onboarding, and once to existing students after they update.
//

import SwiftUI

struct StudentCodeView: View {
    var onDone: (String) -> Void

    @State private var code = ""
    @State private var showError = false
    @FocusState private var focused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.l) {
            Spacer()
            HeroIcon(systemName: "person.badge.key.fill",
                     size: HeroIconSize.screen,
                     color: AppColor.brand,
                     circleFill: AppColor.fill)
                .frame(maxWidth: .infinity)

            Text("Enter your student code")
                .font(AppFont.display())
                .foregroundStyle(AppColor.textPrimary)

            Text("Your teacher gave you a code like P07. You only need to enter it once.")
                .font(AppFont.body())
                .foregroundStyle(AppColor.textSecondary)
                .fixedSize(horizontal: false, vertical: true)

            TextField("P07", text: $code)
                .font(AppFont.title(.bold).monospaced())
                .textInputAutocapitalization(.characters)
                .autocorrectionDisabled()
                .focused($focused)
                .submitLabel(.done)
                .onSubmit(submit)
                .onChange(of: code) { _, _ in showError = false }
                .padding(Spacing.base)
                .background(RoundedRectangle(cornerRadius: Radius.control).fill(AppColor.fill))
                .accessibilityIdentifier("studentCodeField")

            if showError {
                Text("That code doesn't look right. Check with your teacher.")
                    .font(AppFont.footnote())
                    .foregroundStyle(.red)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Text("We use anonymous app usage, like which lessons you finish, to make the app better for you. We never collect your name.")
                .font(AppFont.footnote())
                .foregroundStyle(AppColor.textSecondary)
                .fixedSize(horizontal: false, vertical: true)

            Spacer()

            Button("Continue", action: submit)
                .buttonStyle(PrimaryButtonStyle(fill: AppColor.brand))
                .disabled(code.trimmingCharacters(in: .whitespaces).isEmpty)
                .accessibilityIdentifier("studentCodeContinue")
        }
        .padding(.horizontal, Spacing.l)
        .padding(.bottom, Spacing.xl)
        .background(AppColor.pageBackground)
        .onAppear { focused = true }
    }

    private func submit() {
        guard let valid = Analytics.normalizedCode(code) else {
            showError = true
            return
        }
        Analytics.setStudentCode(valid)
        onDone(valid)
    }
}

#Preview {
    StudentCodeView { _ in }
}
