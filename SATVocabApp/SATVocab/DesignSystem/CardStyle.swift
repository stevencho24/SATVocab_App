//
//  CardStyle.swift
//  SAT Vocab App
//
//  One card surface (replaces 7+ hand-built variants with 4 different radii).
//  Default is a flat grouped-list card (shadowless, background-color separation
//  per FINISH-6); pass an elevation for cards that float over color.
//

import SwiftUI

private struct CardStyleModifier: ViewModifier {
    var padding: CGFloat = Spacing.base
    var fill: Color = AppColor.cardBackground
    var radius: CGFloat = Radius.card
    var elevation: Elevation? = nil

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(fill, in: RoundedRectangle(cornerRadius: radius, style: .continuous))
            .elevation(elevation)
    }
}

extension View {
    /// Standard card surface. `padding` insets the content; nested corners should
    /// use `radius - padding` to stay concentric.
    func cardStyle(
        padding: CGFloat = Spacing.base,
        fill: Color = AppColor.cardBackground,
        radius: CGFloat = Radius.card,
        elevation: Elevation? = nil
    ) -> some View {
        modifier(CardStyleModifier(padding: padding, fill: fill, radius: radius, elevation: elevation))
    }
}
