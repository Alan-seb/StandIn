import SwiftUI

/// Battery Guard warning shown for 30 s before Sleeping (DESIGN §9).
struct GuardBanner: View {
    @Environment(\.theme) private var theme

    var body: some View {
        Text("Battery low — sleeping in 30 seconds unless you plug in.")
            .font(Typography.caption)
            .foregroundStyle(theme.warning)
            .multilineTextAlignment(.center)
            .padding(.horizontal, Metrics.Spacing.medium)
            .padding(.vertical, Metrics.Spacing.small)
            .background(theme.warning.opacity(Theme.Opacity.guardBannerFill), in: Capsule())
            .overlay(Capsule().stroke(theme.warning.opacity(Theme.Opacity.guardBannerStroke), lineWidth: Metrics.hairline))
            .accessibilityAddTraits(.isStaticText)
    }
}
