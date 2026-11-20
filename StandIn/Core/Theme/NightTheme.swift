import SwiftUI

/// Red-only palette for the Night power state (DESIGN §7, §8).
///
/// Everything on screen is tinted `#FF3B30`; photos are dimmed with the same
/// red multiply overlay so no blue or green light reaches the viewer.
enum NightTheme {
    static let theme = Theme(
        appearance: .night,
        background: Theme.Palette.background,
        primary: Theme.nightTint.opacity(Theme.Opacity.nightPrimary),
        secondary: Theme.nightTint.opacity(Theme.Opacity.nightSecondary),
        warning: Theme.nightTint,
        accent: Theme.nightTint,
        cardBorder: Theme.nightTint.opacity(Theme.Opacity.nightCardBorder),
        photoTint: Theme.nightTint
    )
}
