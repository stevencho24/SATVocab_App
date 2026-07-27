//
//  SharedComponents.swift
//  SAT Vocab App
//
//  Reusable building blocks that replace inline-duplicated patterns across the
//  app: quiet tinted banners, hero icons, stat badges, word chips, empty states.
//

import SwiftUI

// MARK: - Banner (quiet tinted info block — 050 bg + deep text, COLOR-10)

struct Banner<Content: View>: View {
    var tint: Color
    var textColor: Color
    var content: Content

    init(tint: Color = AppColor.brandTint,
         textColor: Color = AppColor.brandDeep,
         @ViewBuilder content: () -> Content) {
        self.tint = tint
        self.textColor = textColor
        self.content = content()
    }

    var body: some View {
        content
            .foregroundStyle(textColor)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, Spacing.base)
            .padding(.vertical, Spacing.m)
            .background(tint, in: RoundedRectangle(cornerRadius: Radius.control, style: .continuous))
    }
}

// MARK: - HeroIcon (SF Symbol at a fixed hero size, optional tinted circle)

struct HeroIcon: View {
    let systemName: String
    var size: CGFloat = HeroIconSize.sheet
    var color: Color = AppColor.brandDeep
    var circleFill: Color? = nil

    var body: some View {
        Image(systemName: systemName)
            .font(.system(size: circleFill == nil ? size : size * 0.5, weight: .semibold))
            .foregroundStyle(color)
            .frame(width: size, height: size)
            .background {
                if let circleFill {
                    Circle().fill(circleFill)
                }
            }
    }
}

// MARK: - StatBadge (icon + value, for the top metrics bar)

struct StatBadge: View {
    let systemImage: String
    let value: String
    var tint: Color = AppColor.textSecondary
    var emphasized: Bool = false
    /// When set, the badge becomes a tappable button with a comfortable hit area.
    var action: (() -> Void)? = nil

    private var content: some View {
        HStack(spacing: Spacing.xs) {
            Image(systemName: systemImage)
                .font(AppFont.footnote(.semibold))
                .foregroundStyle(tint)
            Text(value)
                .font(AppFont.footnote(.semibold))
                .foregroundStyle(emphasized ? AppColor.textPrimary : AppColor.textSecondary)
        }
        .padding(.horizontal, Spacing.m)
        .padding(.vertical, Spacing.s)
        // Subtle chip: signals the stat is tappable and groups the icon + number,
        // without shouting (a faint system fill on the white bar).
        .background(action != nil ? AppColor.fill : Color.clear, in: Capsule())
        .contentShape(Capsule())
        .accessibilityElement(children: .combine)
    }

    var body: some View {
        if let action {
            Button(action: action) { content }
                .buttonStyle(StatBadgeButtonStyle())
        } else {
            content
        }
    }
}

/// Gentle press feedback for tappable stat chips.
private struct StatBadgeButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .opacity(configuration.isPressed ? 0.6 : 1)
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

// MARK: - WordChip (tinted vocab chip; shared by lesson + review)

struct WordChip: View {
    enum State { case current, reached, locked }

    let word: String
    let theme: WeekTheme
    var state: State = .reached
    var action: (() -> Void)? = nil

    private var fill: Color {
        switch state {
        case .current: return theme.base
        case .reached: return theme.tint
        case .locked:  return AppColor.fill
        }
    }
    private var textColor: Color {
        switch state {
        case .current: return AppColor.textOnColor
        case .reached: return theme.deep
        case .locked:  return AppColor.textTertiary
        }
    }

    var body: some View {
        let label = Text(word)
            .font(AppFont.footnote(.semibold))
            .foregroundStyle(textColor)
            .padding(.vertical, Spacing.s)
            .padding(.horizontal, Spacing.m)
            .frame(minHeight: 44)
            .background(fill, in: RoundedRectangle(cornerRadius: Radius.chip, style: .continuous))

        if let action {
            Button(action: action) { label }
                .buttonStyle(.plain)
                .disabled(state == .locked)
        } else {
            label
        }
    }
}

// MARK: - EmptyState (styled ContentUnavailableView + optional CTA, FINISH-5)

struct EmptyState<Actions: View>: View {
    let title: String
    let systemImage: String
    var message: String? = nil
    var iconColor: Color = AppColor.brand
    @ViewBuilder var actions: Actions

    var body: some View {
        VStack(spacing: Spacing.base) {
            HeroIcon(systemName: systemImage,
                     size: HeroIconSize.screen,
                     color: iconColor,
                     circleFill: AppColor.brandTint)
            VStack(spacing: Spacing.s) {
                Text(title)
                    .font(AppFont.headline())
                    .foregroundStyle(AppColor.textPrimary)
                if let message {
                    Text(message)
                        .font(AppFont.footnote())
                        .foregroundStyle(AppColor.textSecondary)
                        .multilineTextAlignment(.center)
                }
            }
            actions
        }
        .frame(maxWidth: .infinity)
        .padding(Spacing.l)
    }
}

extension EmptyState where Actions == EmptyView {
    init(title: String, systemImage: String, message: String? = nil,
         iconColor: Color = AppColor.brand) {
        self.init(title: title, systemImage: systemImage, message: message,
                  iconColor: iconColor) { EmptyView() }
    }
}
