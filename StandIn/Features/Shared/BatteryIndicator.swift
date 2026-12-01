import SwiftUI

/// Ambient battery status, using the same tick motif as the full battery tile.
struct BatteryIndicator: View {
    @Environment(AppState.self) private var app
    @Environment(\.theme) private var theme
    var onPhoto = false

    var body: some View {
        let snapshot = app.power.battery
        HStack(spacing: Metrics.Spacing.tight) {
            if snapshot.isCharging {
                Image(systemName: "bolt.fill").accessibilityHidden(true)
            } else {
                DialTicks(progress: snapshot.level ?? 0, tickCount: 12, tint: theme.secondary)
                    .frame(width: Metrics.batteryMarkSize, height: Metrics.batteryMarkSize)
            }
            Text(snapshot.percentText).monospacedDigit()
        }
        .font(Typography.batteryText)
        .foregroundStyle(onPhoto ? theme.ink : theme.secondary)
        .padding(.horizontal, onPhoto ? Metrics.Spacing.small : 0)
        .padding(.vertical, onPhoto ? Metrics.Spacing.tight : 0)
        .background(onPhoto ? theme.background.opacity(Theme.Opacity.photoBacking) : .clear, in: Capsule())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(snapshot.isCharging ? "Battery \(snapshot.percentText), charging" : "Battery \(snapshot.percentText)")
    }
}
