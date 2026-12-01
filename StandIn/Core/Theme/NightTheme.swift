import SwiftUI

/// Red-only palette for the Night power state (DESIGN §7, §8).
///
/// Everything on the display uses a red-only palette. Photos are dimmed with the same
/// red multiply overlay so no blue or green light reaches the viewer.
enum NightTheme {
    static let theme = Theme(
        appearance: .night,
        background: Theme.Palette.background,
        primary: Theme.nightTint.opacity(Theme.Opacity.nightPrimary),
        secondary: Theme.nightTint.opacity(Theme.Opacity.nightSecondary),
        warning: Theme.nightTint,
        accent: Theme.nightTint,
        accentFill: Theme.nightTint,
        cardBorder: Color(red: 42.0 / 255, green: 0, blue: 0),
        photoTint: Theme.nightTint
    )
}
