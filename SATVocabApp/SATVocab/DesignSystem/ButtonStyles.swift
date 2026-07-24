//
//  ButtonStyles.swift
//  SAT Vocab App
//
//  One button system (HIER-16): a single solid primary, a tinted secondary,
//  a plain tertiary, and a capsule pill. Press state reduces elevation/scale
//  (DEPTH-4). All targets are >=50pt tall so the 44pt minimum is never at risk.
//

import SwiftUI

// MARK: - Primary (solid, high-contrast) — one per screen

struct PrimaryButtonStyle: ButtonStyle {
    /// Override the fill for themed contexts (defaults to brand green).
    var fill: Color = AppColor.brand
    var fullWidth: Bool = true

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(AppFont.headline(.bold))
            .foregroundStyle(AppColor.textOnColor)
            .frame(maxWidth: fullWidth ? .infinity : nil)
            .padding(.vertical, Spacing.base)
            .padding(.horizontal, Spacing.l)
            .background(fill, in: RoundedRectangle(cornerRadius: Radius.control, style: .continuous))
            .opacity(configuration.isPressed ? 0.92 : 1)
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

// MARK: - Secondary (tinted fill, not stroke — COLOR-10)

struct SecondaryButtonStyle: ButtonStyle {
    var tint: Color = AppColor.brandTint
    var textColor: Color = AppColor.brandDeep
    var fullWidth: Bool = true

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(AppFont.headline())
            .foregroundStyle(textColor)
            .frame(maxWidth: fullWidth ? .infinity : nil)
            .padding(.vertical, Spacing.base)
            .padding(.horizontal, Spacing.l)
            .background(tint, in: RoundedRectangle(cornerRadius: Radius.control, style: .continuous))
            .opacity(configuration.isPressed ? 0.85 : 1)
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

// MARK: - Pill (capsule, compact CTA) — always >=44pt

struct PillButtonStyle: ButtonStyle {
    var fill: Color = AppColor.brand
    var textColor: Color = AppColor.textOnColor

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(AppFont.footnote(.semibold))
            .foregroundStyle(textColor)
            .padding(.vertical, Spacing.m)
            .padding(.horizontal, Spacing.base)
            .frame(minHeight: 44)
            .background(fill, in: Capsule())
            .opacity(configuration.isPressed ? 0.9 : 1)
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

// MARK: - Tertiary (plain text, brand color)

struct TertiaryButtonStyle: ButtonStyle {
    var textColor: Color = AppColor.brandDeep

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(AppFont.body(.semibold))
            .foregroundStyle(textColor)
            .frame(minHeight: 44)
            .opacity(configuration.isPressed ? 0.6 : 1)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}
