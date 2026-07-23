//
//  InstagramStoryShare.swift
//  SAT Vocab App
//
//  Direct "share to Instagram Story" (Spotify/Strava-style) via Instagram's
//  pasteboard URL scheme: the card lands in the story composer as a sticker
//  over a theme-color gradient. Fully local — no SDK, no network from us;
//  Instagram only opens if installed. Requirements:
//    * `LSApplicationQueriesSchemes` contains `instagram-stories` (Info.plist)
//    * A free Meta app ID (developers.facebook.com) in `metaAppID` — Instagram
//      requires `source_application` since 2022. Empty ID → `isAvailable` is
//      false and callers fall back to the system share sheet (where Instagram's
//      own extension still offers Stories/Feed).
//

import SwiftUI
import UIKit

enum InstagramStoryShare {
    /// Meta (Facebook) app ID. Register the app for free at developers.facebook.com
    /// and paste the ID here to enable the direct story button.
    static let metaAppID = ""

    private static var shareURL: URL? {
        URL(string: "instagram-stories://share?source_application=\(metaAppID)")
    }

    /// True when the direct story button can work: app ID set and Instagram installed.
    static var isAvailable: Bool {
        guard !metaAppID.isEmpty, let url = shareURL else { return false }
        return UIApplication.shared.canOpenURL(url)
    }

    /// Opens Instagram's story composer with the card as a sticker over a
    /// vertical gradient of the week's theme color.
    @discardableResult
    static func shareSticker(_ image: UIImage, themeColor: Color) -> Bool {
        guard isAvailable, let url = shareURL, let png = image.pngData() else { return false }
        let base = UIColor(themeColor)
        let items: [[String: Any]] = [[
            "com.instagram.sharedSticker.stickerImage": png,
            "com.instagram.sharedSticker.backgroundTopColor": hexString(base),
            "com.instagram.sharedSticker.backgroundBottomColor": hexString(lightened(base, by: 0.45)),
        ]]
        // Pasteboard payload expires so the card doesn't linger in the clipboard.
        UIPasteboard.general.setItems(items, options: [.expirationDate: Date().addingTimeInterval(5 * 60)])
        UIApplication.shared.open(url)
        return true
    }

    /// Blends the color toward white (0 = unchanged, 1 = white).
    private static func lightened(_ color: UIColor, by fraction: CGFloat) -> UIColor {
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        color.getRed(&r, green: &g, blue: &b, alpha: &a)
        return UIColor(red: r + (1 - r) * fraction,
                       green: g + (1 - g) * fraction,
                       blue: b + (1 - b) * fraction,
                       alpha: 1)
    }

    private static func hexString(_ color: UIColor) -> String {
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        color.getRed(&r, green: &g, blue: &b, alpha: &a)
        return String(format: "#%02X%02X%02X", Int(r * 255), Int(g * 255), Int(b * 255))
    }
}
