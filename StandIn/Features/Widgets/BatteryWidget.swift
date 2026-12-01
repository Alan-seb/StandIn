import SwiftUI

struct BatteryWidget: View {
    @Environment(\.theme) private var theme
    let battery: BatterySnapshot
    let side: CGFloat

    var body: some View {
        let diameter = max(1, side - Metrics.widgetBatteryInset)
        ZStack {
            DialTicks(progress: battery.level ?? 0)
            VStack(spacing: Metrics.Spacing.small) {
                HStack(alignment: .firstTextBaseline, spacing: Metrics.Spacing.tight) {
                    Text(battery.level.map { Int(($0 * 100).rounded()).formatted() } ?? "—")
                        .font(Typography.cardReadout)
                        .foregroundStyle(theme.ink)
                    if battery.level != nil {
                        Text("%").font(Typography.widgetDial).foregroundStyle(theme.secondary)
                    }
                }
                if battery.isCharging {
                    Label("Charging", systemImage: "bolt.fill").foregroundStyle(theme.accent)
                } else {
                    Text(battery.level == nil ? "Battery unavailable" : "iPhone")
                        .foregroundStyle(theme.secondary)
                }
            }
            .font(Typography.widgetCaption)
            .padding(Metrics.Spacing.medium)
        }
        .frame(width: diameter, height: diameter)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilitySummary)
    }

    private var accessibilitySummary: String {
        guard battery.level != nil else { return "Battery level unavailable" }
        return "Battery, \(battery.percentText), \(battery.isCharging ? "charging" : "on battery")"
    }
}
