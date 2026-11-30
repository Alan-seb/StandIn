import SwiftUI

struct BatteryWidget: View {
    @Environment(\.theme) private var theme
    let battery: BatterySnapshot

    var body: some View {
        VStack(spacing: Metrics.Spacing.small) {
            WidgetRing(progress: battery.level ?? 0, value: battery.percentText)
            if battery.isCharging {
                Label("Charging", systemImage: "bolt.fill")
                    .font(Typography.widgetSecondary)
                    .foregroundStyle(theme.secondary)
            } else {
                Text(battery.level == nil ? "Battery unavailable" : "On battery")
                    .font(Typography.widgetSecondary)
                    .foregroundStyle(theme.secondary)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilitySummary)
    }

    private var accessibilitySummary: String {
        guard battery.level != nil else { return "Battery level unavailable" }
        return "Battery, \(battery.percentText), \(battery.isCharging ? "charging" : "on battery")"
    }
}
