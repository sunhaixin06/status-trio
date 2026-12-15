import SwiftUI

/// The one colour table every DIY surface reads.
///
/// Ant Design separates a *semantic* layer (success / warning / error / brand)
/// from the raw palette underneath it. This enum is that semantic layer for
/// Status Trio DIY: a token names a role, the table owns its numbers, and both
/// the SwiftUI chrome and the Core Graphics strip renderer read the same entry.
/// Adding a colour means adding a token here first — a literal in a view is the
/// thing this type exists to remove.
enum DIYColorToken: String, CaseIterable {
    /// Brand signal: the accent the panel and settings use for structure.
    case signal
    /// Meaning "fine": healthy readings, connected links.
    case success
    /// Meaning "watch this": elevated load, charging amber.
    case warning
    /// Meaning "act now": critical battery, blocked state.
    case critical
    /// The menu-bar strip's accent under the 鸿蒙 language.
    case stripHarmonyAccent
    /// The menu-bar strip's accent under the 澎湃 language.
    case stripHyperOSAccent
}

/// Resolved sRGB components for one token.
///
/// Kept as plain numbers rather than `Color` so the Core Graphics renderer can
/// build a `CGColor` without going through AppKit, and so a test can compare two
/// surfaces' colours exactly.
struct DIYColorValue: Equatable {
    let red: Double
    let green: Double
    let blue: Double
    let alpha: Double

    init(_ red: Double, _ green: Double, _ blue: Double, alpha: Double = 1) {
        self.red = red
        self.green = green
        self.blue = blue
        self.alpha = alpha
    }
}

enum DIYColorTable {
    /// Tokens whose value differs between Light and Dark.
    static func value(_ token: DIYColorToken, dark: Bool) -> DIYColorValue {
        switch token {
        case .signal:
            return dark ? DIYColorValue(0.36, 0.86, 0.80) : DIYColorValue(0.05, 0.45, 0.42)
        case .success:
            return DIYColorValue(0.20, 0.72, 0.47)
        case .warning:
            return DIYColorValue(0.92, 0.66, 0.20)
        case .critical:
            return DIYColorValue(0.90, 0.32, 0.32)
        case .stripHarmonyAccent:
            return dark ? DIYColorValue(0.30, 0.58, 0.97) : DIYColorValue(0.04, 0.35, 0.97)
        case .stripHyperOSAccent:
            return DIYColorValue(1, 0.48, 0)
        }
    }

    static func color(_ token: DIYColorToken, scheme: ColorScheme) -> Color {
        let value = value(token, dark: scheme == .dark)
        return Color(red: value.red, green: value.green, blue: value.blue, opacity: value.alpha)
    }

    /// The accent the menu-bar strip paints under one drawing language.
    static func stripAccent(style: StatusStripStyle, dark: Bool) -> DIYColorValue {
        switch style {
        case .harmony: value(.stripHarmonyAccent, dark: dark)
        case .hyperOS: value(.stripHyperOSAccent, dark: dark)
        }
    }
}
