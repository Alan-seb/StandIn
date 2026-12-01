import SwiftUI

struct PrivacySection: View {
    @Environment(AppState.self) private var app
    @Environment(\.theme) private var theme

    var body: some View {
        Section("Privacy & gestures") {
            Toggle("Haptics for swipes", isOn: Binding(
                get: { app.settings.haptics },
                set: { enabled in app.updateSettings { $0.haptics = enabled } }
            ))
            Toggle("Wake on motion", isOn: Binding(
                get: { app.settings.motionWake },
                set: { enabled in
                    app.privacy.retryMotion()
                    app.updateSettings { $0.motionWake = enabled }
                }
            ))
            .disabled(!app.privacy.motionIsAvailable && !app.settings.motionWake)
            if !app.privacy.motionIsAvailable {
                Text("Motion wake is unavailable. Tap the display to wake it.")
                    .font(Typography.footnote)
                    .foregroundStyle(theme.rowSecondary)
            }

            Toggle("Require Face ID for private content", isOn: Binding(
                get: { app.settings.requireFaceID },
                set: { enabled in Task { await app.setFaceIDGate(enabled) } }
            ))
            .disabled(app.privacy.isAuthenticating || (!app.privacy.canAuthenticate && !app.settings.requireFaceID))
            if !app.privacy.canAuthenticate {
                Text("Set up Face ID or a device passcode to enable the privacy lock.")
                    .font(Typography.footnote)
                    .foregroundStyle(theme.rowSecondary)
            } else if app.privacy.authenticationFailed {
                Text("Authentication was unsuccessful. You can try again.")
                    .font(Typography.footnote)
                    .foregroundStyle(theme.rowSecondary)
            }
        }
        .listRowBackground(theme.rowFill)
    }
}
