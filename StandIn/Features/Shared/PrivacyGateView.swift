import SwiftUI

struct PrivacyGateView: View {
    @Environment(AppState.self) private var app
    @Environment(\.theme) private var theme

    var body: some View {
        VStack(spacing: Metrics.Spacing.medium) {
            Image(systemName: "lock.fill")
                .font(Typography.widgetIcon)
                .accessibilityHidden(true)
            Text("Private display")
                .font(Typography.title)
            Button("Unlock") { Task { _ = await app.unlockPrivateContent() } }
                .font(Typography.dateLine)
                .frame(minHeight: Metrics.minTouchTarget)
                .disabled(app.privacy.isAuthenticating)
            if app.privacy.authenticationFailed {
                Text("Couldn’t unlock. Try again.")
                    .foregroundStyle(theme.secondary)
                    .font(Typography.widgetCaption)
            }
        }
        .foregroundStyle(theme.primary)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(theme.background)
    }
}
