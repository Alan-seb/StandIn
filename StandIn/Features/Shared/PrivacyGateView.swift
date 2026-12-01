import SwiftUI

struct PrivacyGateView: View {
    @Environment(AppState.self) private var app
    @Environment(\.theme) private var theme

    var body: some View {
        VStack(spacing: Metrics.Spacing.small) {
            Image(systemName: "lock")
                .font(Typography.widgetIcon)
                .foregroundStyle(theme.secondary)
                .accessibilityHidden(true)
            Text("Private display")
                .font(Typography.title)
                .accessibilityAddTraits(.isHeader)
            Text("Widgets and photos are hidden until you unlock. Clock and alarms stay available.")
                .font(Typography.widgetSecondary)
                .foregroundStyle(theme.secondary)
                .multilineTextAlignment(.center)
            InstrumentButton("Unlock", icon: "faceid", style: .accent) {
                Task { _ = await app.unlockPrivateContent() }
            }
            .disabled(app.privacy.isAuthenticating)
            if app.privacy.authenticationFailed {
                Text("Couldn’t unlock. Try again.")
                    .foregroundStyle(theme.secondary)
                    .font(Typography.widgetCaption)
            }
        }
        .foregroundStyle(theme.ink)
        .padding(.horizontal, Metrics.outerMargin)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(theme.background)
        .environment(\.theme, .resolved(appearance: theme.appearance, accent: .orange))
    }
}
