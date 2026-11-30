import SwiftUI

struct WelcomeView: View {
    @Environment(\.theme) private var theme
    @State private var index = 0
    let onFinish: () -> Void

    private let steps = [
        (title: "StandIn", detail: "An always-glanceable display for your desk or nightstand.", icon: "clock"),
        (title: "Set it sideways", detail: "Keep StandIn open in landscape. Lower brightness and use Clock to save battery.", icon: "iphone.landscape"),
        (title: "Open on unplug", detail: "In Shortcuts, create a Charger Is Disconnected automation that runs Start StandIn.", icon: "bolt.slash")
    ]

    var body: some View {
        VStack(spacing: Metrics.Spacing.medium) {
            Image(systemName: steps[index].icon)
                .font(Typography.widgetIcon)
                .accessibilityHidden(true)
            Text(steps[index].title)
                .font(Typography.title)
                .accessibilityAddTraits(.isHeader)
            Text(steps[index].detail)
                .font(Typography.widgetSecondary)
                .foregroundStyle(theme.secondary)
                .multilineTextAlignment(.center)
            HStack(spacing: Metrics.Spacing.large) {
                Button("Skip", action: onFinish)
                    .foregroundStyle(theme.secondary)
                    .frame(minWidth: Metrics.minTouchTarget, minHeight: Metrics.minTouchTarget)
                Button(index == steps.count - 1 ? "Start" : "Continue") {
                    if index == steps.count - 1 { onFinish() } else { index += 1 }
                }
                .frame(minWidth: Metrics.minTouchTarget, minHeight: Metrics.minTouchTarget)
            }
        }
        .foregroundStyle(theme.primary)
        .padding(Metrics.outerMargin)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
