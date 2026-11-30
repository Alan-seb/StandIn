import SwiftUI

/// Rendering mode of the display (DESIGN §7).
enum ThemeAppearance: String, Codable, CaseIterable, Sendable {
    case normal
    case night
}

/// Resolved design tokens for the current appearance.
///
/// Views must never declare `Color` literals: read tokens from the environment
/// (`@Environment(\.theme)`) so Night mode and future palettes stay consistent.
struct Theme: Equatable {
    let appearance: ThemeAppearance
    let background: Color
    let primary: Color
    let secondary: Color
    let warning: Color
    let accent: Color
    let cardBorder: Color
    /// Multiply overlay used for photos in Night mode. `nil` in normal mode.
    let photoTint: Color?

    var isNight: Bool { appearance == .night }

    /// Accent for a persisted `ColorToken`. Night mode only allows red light.
    func color(for token: ColorToken) -> Color {
        isNight ? Self.nightTint : token.readableColor
    }
}

// MARK: - Tokens

extension Theme {
    /// Alpha tokens (DESIGN §7). Views use these names, never raw opacity values.
    enum Opacity {
        static let secondary: Double = 0.60
        static let nightPrimary: Double = 1
        static let nightSecondary: Double = 0.94
        static let cardBorder: Double = 0.12
        static let nightCardBorder: Double = 0.18
        static let pageDotActive: Double = 0.85
        static let pageDotInactive: Double = 0.25
        static let photoOverlay: Double = 0.60
        static let photoTint: Double = 0.30
        static let alarmPulseDim: Double = 0.65
        static let photoChrome: Double = 0.55
        static let guardBannerFill: Double = 0.15
        static let guardBannerStroke: Double = 0.40
    }

    /// Palette literals from DESIGN §7 — the only place raw color values live.
    enum Palette {
        static let background = Color.black
        static let white = Color.white
        static let orange = Color(red: 1.000, green: 0.624, blue: 0.039)
        static let green = Color(red: 0.188, green: 0.820, blue: 0.345)
        static let cyan = Color(red: 0.392, green: 0.824, blue: 1.000)
        static let pink = Color(red: 1.000, green: 0.216, blue: 0.373)
        static let purple = Color(red: 0.749, green: 0.353, blue: 0.949)
        static let warning = orange
        static let readablePink = Color(red: 1.000, green: 0.373, blue: 0.498)
        static let readablePurple = Color(red: 0.787, green: 0.450, blue: 0.957)
        static let nightTint = Color(red: 1, green: 0, blue: 0)
    }

    /// Shared red used by Night mode (DESIGN §7: no blue or green light).
    static let nightTint = Palette.nightTint

    static func normal(accent token: ColorToken = .white) -> Theme {
        Theme(
            appearance: .normal,
            background: Palette.background,
            primary: token.readableColor,
            secondary: Palette.white.opacity(Opacity.secondary),
            warning: Palette.warning,
            accent: token.readableColor,
            cardBorder: Palette.white.opacity(Opacity.cardBorder),
            photoTint: nil
        )
    }

    static func night() -> Theme {
        NightTheme.theme
    }

    static func resolved(appearance: ThemeAppearance, accent token: ColorToken) -> Theme {
        switch appearance {
        case .normal:
            return normal(accent: token)
        case .night:
            return night()
        }
    }

    static let standard = Theme.normal()
}

// MARK: - Environment

private struct ThemeEnvironmentKey: EnvironmentKey {
    static let defaultValue: Theme = .standard
}

extension EnvironmentValues {
    /// Current design tokens. Injected by `RootPager` so every view sees the right palette.
    var theme: Theme {
        get { self[ThemeEnvironmentKey.self] }
        set { self[ThemeEnvironmentKey.self] = newValue }
    }
}
