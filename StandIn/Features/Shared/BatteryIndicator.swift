import SwiftUI

/// Always-visible battery readout (DESIGN §11), never a fake percentage.
struct BatteryIndicator: View {
    @Environment(AppState.self) private var app
    @Environment(\.theme) private var theme

    var body: some View {
        let snapshot = app.power.battery

        HStack(spacing: Metrics.Spacing.tight) {
            if snapshot.isCharging {
                Image(systemName: "bolt.fill")
                    .accessibilityHidden(true)
            }
            Image(systemName: snapshot.symbolName)
                .accessibilityHidden(true)
            Text(snapshot.percentText)
                .monospacedDigit()
        }
        .font(Typography.batteryText)
        .foregroundStyle(theme.secondary)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(snapshot.isCharging ? "Battery \(snapshot.percentText), charging" : "Battery \(snapshot.percentText)")
    }
}
