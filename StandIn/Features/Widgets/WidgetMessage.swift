import SwiftUI

struct WidgetMessage: View {
    @Environment(\.theme) private var theme
    let icon: String
    let title: String
    let detail: String
    var actionTitle: String?
    var actionIcon: String?
    var action: (() -> Void)?

    var body: some View {
        VStack(spacing: Metrics.Spacing.small) {
            Image(systemName: icon)
                .font(Typography.widgetIcon)
                .accessibilityHidden(true)
            VStack(spacing: Metrics.Spacing.tight) {
                Text(title)
                    .font(Typography.widgetTitle)
                    .lineLimit(2)
                    .minimumScaleFactor(Metrics.widgetTextScale)
                Text(detail)
                    .font(Typography.widgetCaption)
                    .foregroundStyle(theme.secondary)
                    .lineLimit(3)
                    .minimumScaleFactor(Metrics.widgetTextScale)
            }
            .accessibilityElement(children: .combine)
            if let actionTitle, let action {
                Button(action: action) {
                    Label {
                        Text(actionTitle)
                    } icon: {
                        if let actionIcon { Image(systemName: actionIcon) }
                    }
                    .font(Typography.widgetCaption)
                    .frame(minWidth: Metrics.minTouchTarget, minHeight: Metrics.minTouchTarget)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .multilineTextAlignment(.center)
    }
}
