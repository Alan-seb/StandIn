import SwiftUI

struct WelcomeArtwork: View {
    @Environment(\.theme) private var theme
    let step: Int

    var body: some View {
        switch step {
        case 0:
            VStack(spacing: Metrics.Spacing.medium) {
                Canvas { context, size in
                    let center = CGPoint(x: size.width / 2, y: size.height / 2)
                    for index in 0..<12 {
                        let fraction = Double(index) / 12
                        var tick = Path()
                        tick.move(to: DialTicks.point(at: fraction, radius: size.width * 0.44, center: center))
                        tick.addLine(to: DialTicks.point(at: fraction, radius: size.width * (index == 0 ? 0.14 : 0.28), center: center))
                        context.stroke(tick, with: .color(index == 0 ? theme.accentFill : theme.ink),
                                       style: StrokeStyle(lineWidth: size.width * 0.075, lineCap: .round))
                    }
                }
                .frame(width: 96, height: 96)
                Text("StandIn")
                    .font(.system(size: 40, weight: .bold, design: .rounded))
                    .foregroundStyle(theme.ink)
            }
        case 1:
            ZStack(alignment: .topTrailing) {
                VStack(spacing: Metrics.Spacing.medium) {
                    Text("10:42")
                        .font(.system(size: 40, weight: .semibold, design: .rounded).monospacedDigit())
                        .foregroundStyle(theme.ink)
                        .frame(width: 196, height: 94)
                        .background(theme.background, in: RoundedRectangle(cornerRadius: 18))
                        .overlay { RoundedRectangle(cornerRadius: 18).strokeBorder(theme.ink, lineWidth: 3) }
                        .rotationEffect(.degrees(-12))
                    Path { path in
                        path.move(to: CGPoint(x: 0, y: 22))
                        path.addLines([CGPoint(x: 36, y: 2), CGPoint(x: 132, y: 2), CGPoint(x: 166, y: 22)])
                    }
                    .stroke(theme.railInactive, style: StrokeStyle(lineWidth: 3, lineJoin: .round))
                    .frame(width: 166, height: 24)
                    Rectangle()
                        .fill(theme.cardBorder)
                        .frame(width: 230, height: Metrics.hairline)
                }
                Image(systemName: "sun.max")
                    .font(Typography.dateLine)
                    .foregroundStyle(theme.accent)
                    .offset(x: Metrics.Spacing.medium, y: -Metrics.Spacing.large)
            }
        default:
            VStack(spacing: Metrics.Spacing.small) {
                shortcut("Charger", icon: "bolt")
                shortcut("Is Disconnected", icon: "xmark")
                shortcut("Open StandIn", icon: "iphone", accent: true)
            }
        }
    }

    private func shortcut(_ title: String, icon: String, accent: Bool = false) -> some View {
        Label(title, systemImage: icon)
            .font(Typography.widgetSecondary.weight(.semibold))
            .foregroundStyle(accent ? theme.accent : theme.ink)
            .padding(.horizontal, Metrics.Spacing.medium)
            .frame(maxWidth: 240, minHeight: Metrics.minTouchTarget, alignment: .leading)
            .overlay {
                RoundedRectangle(cornerRadius: Metrics.Spacing.medium).strokeBorder(theme.cardBorder, lineWidth: Metrics.hairline)
            }
    }
}
