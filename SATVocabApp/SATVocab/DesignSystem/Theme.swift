//
//  Theme.swift
//  SAT Vocab App
//
//  Central design-token system derived from *Refactoring UI* (book v1.0.2,
//  Color Palettes v1.1.0 — Palette 12). Everything visual should route through
//  these tokens: no ad-hoc Color literals, .system(size:) values, or magic
//  paddings/radii elsewhere in the app.
//
//  Structure (per the book):
//    - Palette   : full color ramps (greys + primary + accents), defined up front
//    - AppColor  : semantic tokens (what a color MEANS), the app-facing API
//    - WeekTheme : 5 curated theme ramps that cycle across the 25 weeks
//    - AppFont   : fixed type scale, two weights, rounded display voice
//    - Spacing / Radius : 4-pt spacing scale and one rounded-corner strategy
//

import SwiftUI

// MARK: - Color utilities

extension Color {
    /// Build a Color from a 0xRRGGBB literal.
    init(hex: UInt) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: 1
        )
    }

    /// Light/dark adaptive color from two hex literals.
    static func adaptive(light: UInt, dark: UInt) -> Color {
        Color(uiColor: UIColor { traits in
            traits.userInterfaceStyle == .dark
                ? UIColor(Color(hex: dark))
                : UIColor(Color(hex: light))
        })
    }
}

// MARK: - Palette (full ramps, never generated on the fly)

enum Palette {
    // Primary — Green
    static let green050 = Color(hex: 0xE3F9E5)
    static let green100 = Color(hex: 0xC1EAC5)
    static let green200 = Color(hex: 0xA3D9A5)
    static let green300 = Color(hex: 0x7BC47F)
    static let green400 = Color(hex: 0x57AE5B)
    static let green500 = Color(hex: 0x3F9142)   // buttons / active
    static let green600 = Color(hex: 0x2F8132)
    static let green700 = Color(hex: 0x207227)
    static let green800 = Color(hex: 0x0E5814)
    static let green900 = Color(hex: 0x05400A)

    // Neutrals — Grey (three text colors + surfaces)
    static let grey050 = Color(hex: 0xF7F7F7)
    static let grey100 = Color(hex: 0xE1E1E1)
    static let grey200 = Color(hex: 0xCFCFCF)
    static let grey300 = Color(hex: 0xB1B1B1)
    static let grey400 = Color(hex: 0x9E9E9E)
    static let grey500 = Color(hex: 0x7E7E7E)
    static let grey600 = Color(hex: 0x626262)
    static let grey700 = Color(hex: 0x515151)
    static let grey800 = Color(hex: 0x3B3B3B)
    static let grey900 = Color(hex: 0x222222)   // primary text (never pure black)

    // Accent — Purple (prizes / achievements / premium)
    static let purple050 = Color(hex: 0xEAE2F8)
    static let purple100 = Color(hex: 0xCFBCF2)
    static let purple500 = Color(hex: 0x653CAD)
    static let purple700 = Color(hex: 0x421987)
    static let purple900 = Color(hex: 0x240754)

    // Semantic — Red (wrong answer / destructive)
    static let red050 = Color(hex: 0xFFEEEE)
    static let red100 = Color(hex: 0xFACDCD)
    static let red500 = Color(hex: 0xBA2525)
    static let red700 = Color(hex: 0x911111)

    // Semantic — Yellow (streaks / stars / warnings)
    static let yellow050 = Color(hex: 0xFFFAEB)
    static let yellow100 = Color(hex: 0xFCEFC7)
    static let yellow400 = Color(hex: 0xF7D070)
    static let yellow500 = Color(hex: 0xE9B949)
    static let yellow600 = Color(hex: 0xC99A2E)
    static let yellow700 = Color(hex: 0xA27C1A)
}

// MARK: - Semantic color tokens (the app-facing API)

enum AppColor {
    // Brand / primary action.
    // `brand` (the solid button/active fill) stays fixed — a saturated 500 reads
    // on both light and dark surfaces. The tint/deep pair flips for dark mode:
    // light = pale bg + dark text, dark = dark bg + bright text (COLOR-10).
    static let brand = Palette.green500
    static let brandDeep = Color.adaptive(light: 0x207227, dark: 0x8AD08E)
    static let brandTint = Color.adaptive(light: 0xE3F9E5, dark: 0x14351C)
    static let brandLight = Color.adaptive(light: 0xC1EAC5, dark: 0x1F5029)

    // Text — exactly three (HIER-4), adaptive for dark mode
    static let textPrimary = Color.adaptive(light: 0x222222, dark: 0xF2F3F5)
    static let textSecondary = Color.adaptive(light: 0x626262, dark: 0xADB3BA)
    static let textTertiary = Color.adaptive(light: 0x7E7E7E, dark: 0x8A9099)
    static let textOnColor = Color.white

    // Surfaces — keep the semantic system colors (already dark-mode correct)
    static let pageBackground = Color(.systemGroupedBackground)
    static let cardBackground = Color(.secondarySystemGroupedBackground)
    static let barBackground = Color(.systemBackground)
    static let fill = Color(.tertiarySystemFill)      // thin tracks (progress, waveform)
    static let mutedSurface = Color(.systemFill)       // neutral disc/pill (locked circle, dots)
    static let hairline = Color(.separator)

    // Semantic states (tinted-bg + deep-text pattern, COLOR-10 "flip the contrast").
    // Tints and their text pairs are adaptive so a "success" chip is a dark green
    // on dark backgrounds, not a glaring near-white block.
    static let successTint = Color.adaptive(light: 0xE3F9E5, dark: 0x14351C)
    static let successText = Color.adaptive(light: 0x207227, dark: 0x8AD08E)
    static let dangerTint = Color.adaptive(light: 0xFFEEEE, dark: 0x3A1414)
    static let dangerText = Color.adaptive(light: 0x911111, dark: 0xF29B9B)
    static let danger = Color.adaptive(light: 0xBA2525, dark: 0xE66A6A) // destructive text / solid

    static let streak = Palette.yellow500       // flame, streak fill (reads on both modes)
    static let streakBright = Palette.yellow400 // on dark / on-color surfaces
    static let streakDeep = Color.adaptive(light: 0xA27C1A, dark: 0xF7D070)

    static let prize = Palette.purple500
    static let prizeTint = Color.adaptive(light: 0xEAE2F8, dark: 0x281748)
    static let prizeDeep = Color.adaptive(light: 0x421987, dark: 0xC0A9E6)

    static let warningTint = Color.adaptive(light: 0xFFFAEB, dark: 0x3A2E0C)
    static let warningText = Color.adaptive(light: 0xA27C1A, dark: 0xF7D070)

    static let freeze = Color(hex: 0x2BB0C4)    // single streak-freeze token
}

// MARK: - Week theme ramps (5 curated hues, cycled across 25 weeks)

/// One week's color identity. Every former `themeColor.opacity(x)` maps to one
/// of these four stops instead of an ad-hoc opacity.
struct WeekTheme {
    let tint: Color    // 050 — chip / tinted card backgrounds
    let light: Color   // 100 — secondary fills, de-emphasized heroes
    let surface: Color // 200 — pastel hero-band surface (Steven: lighter/Google-style)
    let base: Color    // 500 — solid hero fill, progress fill, active accents
    let deep: Color    // 700 — text / icons on tint (COLOR-5)

    // Five hues. `base` stays saturated (primary actions/current circle keep white
    // content); `surface` is the pastel container for the big week-hero band so the
    // lesson blocks read light/airy instead of dark. `tint`/`light`/`surface`/`deep`
    // adapt so in dark mode a themed hero becomes a muted dark hue with bright text.
    static let green = WeekTheme(
        tint: .adaptive(light: 0xE3F9E5, dark: 0x14351C),
        light: .adaptive(light: 0xC1EAC5, dark: 0x1F5029),
        surface: .adaptive(light: 0xBEE8C2, dark: 0x1C4A26),
        base: Color(hex: 0x3F9142),
        deep: .adaptive(light: 0x207227, dark: 0x8AD08E))
    static let blue = WeekTheme(
        tint: .adaptive(light: 0xE6F6FF, dark: 0x0C2A3F),
        light: .adaptive(light: 0xB6E0FE, dark: 0x14405E),
        surface: .adaptive(light: 0xBBDEFB, dark: 0x123B57),
        base: Color(hex: 0x2680C2),
        deep: .adaptive(light: 0x10559A, dark: 0x8CC8F0))
    static let purple = WeekTheme(
        tint: .adaptive(light: 0xEAE2F8, dark: 0x281748),
        light: .adaptive(light: 0xCFBCF2, dark: 0x3A2266),
        surface: .adaptive(light: 0xD8C8F2, dark: 0x342056),
        base: Color(hex: 0x653CAD),
        deep: .adaptive(light: 0x421987, dark: 0xC0A9E6))
    static let teal = WeekTheme(
        tint: .adaptive(light: 0xE0FCFF, dark: 0x08282C),
        light: .adaptive(light: 0xBEF8FD, dark: 0x0F3C42),
        surface: .adaptive(light: 0xB2EBF0, dark: 0x0D3940),
        base: Color(hex: 0x0E7C86),
        deep: .adaptive(light: 0x05606E, dark: 0x86DEE4))
    static let amber = WeekTheme(
        tint: .adaptive(light: 0xFEECDC, dark: 0x3A1D0C),
        light: .adaptive(light: 0xFAD4B8, dark: 0x5A2E13),
        surface: .adaptive(light: 0xF8D5B0, dark: 0x552B12),
        base: Color(hex: 0xC85D21),
        deep: .adaptive(light: 0x8A3B12, dark: 0xF2AE7D))

    static let ramps: [WeekTheme] = [green, blue, purple, teal, amber]

    /// Stable hue for a zero-based week/group index.
    static func forWeek(_ index: Int) -> WeekTheme {
        let i = ((index % ramps.count) + ramps.count) % ramps.count
        return ramps[i]
    }
}

// MARK: - Typography (fixed scale, 2 weights, rounded display voice)

enum AppFont {
    static func caption(_ w: Font.Weight = .regular) -> Font { .system(size: 12, weight: w) }
    static func footnote(_ w: Font.Weight = .regular) -> Font { .system(size: 14, weight: w) }
    static func body(_ w: Font.Weight = .regular) -> Font { .system(size: 16, weight: w) }
    static func headline(_ w: Font.Weight = .semibold) -> Font { .system(size: 18, weight: w) }
    static func title(_ w: Font.Weight = .bold) -> Font { .system(size: 24, weight: w) }
    /// Celebration / completion heroes, streak numbers — playful rounded voice.
    static func display(_ w: Font.Weight = .bold) -> Font { .system(size: 30, weight: w, design: .rounded) }
    static func displayXL(_ w: Font.Weight = .bold) -> Font { .system(size: 36, weight: w, design: .rounded) }
}

// MARK: - Spacing (4-pt scale, adjacent steps >=25% apart)

enum Spacing {
    static let xs: CGFloat = 4
    static let s: CGFloat = 8
    static let m: CGFloat = 12
    static let base: CGFloat = 16
    static let l: CGFloat = 24
    static let xl: CGFloat = 32
    static let xxl: CGFloat = 48
}

// MARK: - Corner radius (one friendly/rounded strategy, continuous corners)

enum Radius {
    static let chip: CGFloat = 8      // word chips, small tags
    static let control: CGFloat = 12  // buttons, inputs, banners
    static let card: CGFloat = 16     // card surfaces
    static let hero: CGFloat = 20     // share card outer, QR popup
}

// MARK: - Hero icon sizes (SPACE-7: icons get fixed sizes)

enum HeroIconSize {
    static let sheet: CGFloat = 48   // sheet / section hero
    static let screen: CGFloat = 64  // full-screen hero
}
