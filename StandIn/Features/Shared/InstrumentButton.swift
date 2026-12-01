import SwiftUI

struct InstrumentButton: View {
    @Environment(\.theme) private var theme

    enum Style { case accent, neutral, plain }
    let title: String
    let icon: String?
    let style: Style
    let diameter: CGFloat?
    let iconOnly: Bool
    let action: () -> Void

    init(_ title: String, icon: String? = nil, style: Style = .neutral,
         diameter: CGFloat? = nil, iconOnly: Bool = false, action: @escaping () -> Void) {
        self.title = title
        self.icon = icon
        self.style = style
        self.diameter = diameter
        self.iconOnly = iconOnly
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            Group {
                if let icon {
                    if iconOnly {
                        Image(systemName: icon)
                    } else if diameter != nil {
                        VStack(spacing: Metrics.Spacing.tight) {
                            Image(systemName: icon)
                            Text(title).font(Typography.footnote)
                        }
                    } else {
                        Label(title, systemImage: icon)
                    }
                } else {
                    Text(title)
                }
            }
            .font(Typography.widgetCaption)
            .foregroundStyle(style == .accent ? theme.background : theme.ink)
            .padding(.horizontal, diameter == nil ? Metrics.Spacing.medium : 0)
            .frame(minWidth: Metrics.minTouchTarget, minHeight: Metrics.minTouchTarget)
            .frame(width: diameter, height: diameter)
            .background(fill, in: Capsule())
            .overlay {
                if theme.isNight && style == .neutral {
                    Capsule().strokeBorder(theme.accentFill, lineWidth: Metrics.hairline)
                }
            }
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(title)
    }

    private var fill: Color {
        switch style {
        case .accent: theme.accentFill
        case .neutral: theme.controlFill
        case .plain: .clear
        }
    }
}
