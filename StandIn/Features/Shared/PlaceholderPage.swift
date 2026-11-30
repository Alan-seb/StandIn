import SwiftUI

/// Empty state for pages that arrive in a later phase (DESIGN §9).
///
/// Names the phase explicitly so a placeholder is never mistaken for a bug.
struct PlaceholderPage: View {
    let systemImage: String
    let title: String
    let note: String

    @Environment(\.theme) private var theme

    var body: some View {
        VStack(spacing: Metrics.Spacing.medium) {
            Image(systemName: systemImage)
                .font(.system(size: Metrics.placeholderGlyph, weight: .light))
                .foregroundStyle(theme.secondary)

            Text(title)
                .font(Typography.title)
                .foregroundStyle(theme.primary)
                .accessibilityAddTraits(.isHeader)

            Text(note)
                .font(Typography.caption)
                .foregroundStyle(theme.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(Metrics.outerMargin)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
