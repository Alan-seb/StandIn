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
    let accentFill: Color
    let cardBorder: Color
    /// Multiply overlay used for photos in Night mode. `nil` in normal mode.
    let photoTint: Color?

    var isNight: Bool { appearance == .night }
    var ink: Color { isNight ? Theme.nightTint : Palette.white }
    var unlitTick: Color { isNight ? nightRed(61) : Palette.unlitTick }
    var controlFill: Color { isNight ? background : Palette.controlFill }
    var rowFill: Color { isNight ? background : Palette.rowFill }
    var separator: Color { isNight ? nightRed(61) : Palette.separator }
    var railInactive: Color { isNight ? nightRed(85) : Palette.railInactive }
    var grabber: Color { isNight ? nightRed(74) : Palette.grabber }
    var rowSecondary: Color { isNight ? secondary : Palette.rowSecondary }

    private func nightRed(_ component: Double) -> Color {
        Color(red: component / 255, green: 0, blue: 0)
    }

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
        static let dialPaused: Double = 0.45
        static let pageDotActive: Double = 0.85
        static let pageDotInactive: Double = 0.25
        static let photoBacking: Double = 0.72
        static let photoTint: Double = 0.30
        static let portraitEdgeShade: Double = 0.55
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
        static let separator = Color(red: 44.0 / 255, green: 44.0 / 255, blue: 46.0 / 255)
        static let railInactive = Color(white: 74.0 / 255)
        static let grabber = Color(red: 58.0 / 255, green: 58.0 / 255, blue: 60.0 / 255)
        static let cardLine = Color(white: 31.0 / 255)
        static let unlitTick = Color(white: 43.0 / 255)
        static let rowFill = Color(red: 28.0 / 255, green: 28.0 / 255, blue: 30.0 / 255)
        static let rowSecondary = Color(white: 171.0 / 255)
        static let controlFill = Color(red: 38.0 / 255, green: 38.0 / 255, blue: 40.0 / 255)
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
            accentFill: token.color,
            cardBorder: Palette.cardLine,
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
