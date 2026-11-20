import SwiftUI

/// Phase 0 shell: proves landscape lock, true-black launch and theme tokens.
/// Phase 1 replaces this body with `RootPager` (Widgets · Photos · Clock).
struct RootView: View {
    @Environment(\.theme) private var theme

    var body: some View {
        ZStack {
            theme.background
                .ignoresSafeArea()

            VStack(spacing: Metrics.Spacing.small) {
                Text("StandIn")
                    .font(Typography.title)
                    .foregroundStyle(theme.primary)
                    .accessibilityAddTraits(.isHeader)

                Text("Unplugged bedside display")
                    .font(Typography.caption)
                    .foregroundStyle(theme.secondary)
            }
            .multilineTextAlignment(.center)
            .padding(Metrics.outerMargin)
        }
        .statusBarHidden(true)
    }
}

#Preview("Phase 0 shell") {
    RootView()
        .preferredColorScheme(.dark)
}
