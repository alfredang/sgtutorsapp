import SwiftUI

/// Central theme tokens — the single source of color truth (mirrors the web
/// app's indigo brand palette). Never use raw Color literals in views.
///
/// The app ships a fixed white theme: `background` and `card` are both pure
/// white, so surfaces are separated by `hairline` strokes rather than by a
/// grey backdrop. `UIUserInterfaceStyle: Light` in Info.plist pins the system
/// colours used elsewhere (separators, labels) to their light-mode variants.
enum Theme {
    static let accent = Color(red: 0x4F / 255, green: 0x46 / 255, blue: 0xE5 / 255) // #4f46e5
    static let accentLight = Color(red: 0x63 / 255, green: 0x66 / 255, blue: 0xF1 / 255) // #6366f1
    static let card = Color.white
    static let background = Color.white
    static let hairline = Color(white: 0.90)
    static let chip = Color(white: 0.95)
    static let star = Color.orange
    static let verified = Color.green
    static let featured = Color(red: 0.95, green: 0.72, blue: 0.10)
}

extension View {
    /// A white card separated from the white page by a hairline stroke.
    func cardSurface(cornerRadius: CGFloat = 14) -> some View {
        background(Theme.card, in: RoundedRectangle(cornerRadius: cornerRadius))
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(Theme.hairline, lineWidth: 1))
    }

    /// Replaces a List/Form's default grouped backdrop with the white page.
    func whitePage() -> some View {
        scrollContentBackground(.hidden).background(Theme.background)
    }
}
