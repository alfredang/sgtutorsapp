import SwiftUI

/// Central theme tokens — the single source of color truth (mirrors the web
/// app's indigo brand palette). Never use raw Color literals in views.
enum Theme {
    static let accent = Color(red: 0x4F / 255, green: 0x46 / 255, blue: 0xE5 / 255) // #4f46e5
    static let accentLight = Color(red: 0x63 / 255, green: 0x66 / 255, blue: 0xF1 / 255) // #6366f1
    static let card = Color(.secondarySystemGroupedBackground)
    static let background = Color(.systemGroupedBackground)
    static let star = Color.orange
    static let verified = Color.green
    static let featured = Color(red: 0.95, green: 0.72, blue: 0.10)
}
