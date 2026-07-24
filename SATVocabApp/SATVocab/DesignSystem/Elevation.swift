//
//  Elevation.swift
//  SAT Vocab App
//
//  Fixed elevation scale (DEPTH-3/5). SwiftUI's shadow radius ~= CSS blur / 2.
//  Grouped-list surfaces stay shadowless — background-color separation is the
//  book's preferred border replacement (FINISH-6). Reach for these only when an
//  element genuinely floats above the page (cards over color, FABs, modals).
//

import SwiftUI

enum Elevation {
    case raised   // cards floating over color, FABs, lesson circles
    case overlay  // popovers, sheets-as-cards, QR popup
    case modal    // full modals over a scrim
}

private struct ElevationModifier: ViewModifier {
    let level: Elevation

    func body(content: Content) -> some View {
        switch level {
        case .raised:
            content
                .shadow(color: .black.opacity(0.12), radius: 1, y: 1)
                .shadow(color: .black.opacity(0.15), radius: 3, y: 3)
        case .overlay:
            content
                .shadow(color: .black.opacity(0.10), radius: 3, y: 3)
                .shadow(color: .black.opacity(0.15), radius: 10, y: 10)
        case .modal:
            content
                .shadow(color: .black.opacity(0.20), radius: 20, y: 15)
        }
    }
}

extension View {
    /// Apply an elevation shadow. Passing nil is a no-op, so callers can toggle
    /// elevation inline (e.g. only the current week's card floats).
    @ViewBuilder
    func elevation(_ level: Elevation?) -> some View {
        if let level {
            modifier(ElevationModifier(level: level))
        } else {
            self
        }
    }
}
