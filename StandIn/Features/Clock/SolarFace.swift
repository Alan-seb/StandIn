import SwiftUI

struct SolarFace: View {
    @Environment(AppState.self) private var app
    @Environment(\.theme) private var theme
    let config: FaceConfig
    let date: Date
    let size: CGSize

    var body: some View {
        let position = SolarPosition(at: date, solarDay: app.solarDay)
        let width = max(1, size.width - 2 * (Metrics.clockFaceInset + Metrics.Spacing.extraLarge))
        let horizon = size.height * 0.70
        let top = Metrics.landscapeCutoutAllowance

        return ZStack(alignment: .top) {
            Canvas { context, _ in
                let center = size.width / 2
                var baseline = Path()
                baseline.move(to: CGPoint(x: Metrics.clockFaceInset, y: horizon))
                baseline.addLine(to: CGPoint(x: size.width - Metrics.clockFaceInset, y: horizon))
                context.stroke(baseline, with: .color(theme.cardBorder), lineWidth: Metrics.hairline)

                for index in 0..<49 {
                    let fraction = Double(index) / 48
                    let angle = Double.pi * (1 - fraction)
                    let point = arcPoint(angle, center: center, width: width, height: horizon - top, horizon: horizon)
                    let isMajor = index.isMultiple(of: 6)
                    let length = isMajor ? 12.0 : 7.0
                    let dx = cos(angle) / (width / 2)
                    let dy = -sin(angle) / max(1, horizon - top)
                    let norm = max(0.001, hypot(dx, dy))
                    var mark = Path()
                    mark.move(to: point)
                    mark.addLine(to: CGPoint(x: point.x + dx / norm * length, y: point.y + dy / norm * length))
                    let lit = position.map { $0.daylight && fraction <= $0.progress } ?? false
                    context.stroke(mark, with: .color(lit ? theme.accentFill : theme.unlitTick),
                                   style: StrokeStyle(lineWidth: isMajor ? 2.4 : 1.6, lineCap: .round))
                }

                if let position {
                    let angle = Double.pi * (1 - position.progress)
                    let point = arcPoint(angle, center: center, width: width, height: horizon - top, horizon: horizon)
                    context.fill(Path(ellipseIn: CGRect(x: point.x - 13, y: point.y - 13, width: 26, height: 26)),
                                 with: .color(theme.background))
                    context.fill(Path(ellipseIn: CGRect(x: point.x - 9, y: point.y - 9, width: 18, height: 18)),
                                 with: .color(theme.accentFill))
                }
            }
            .accessibilityHidden(true)

            VStack(spacing: Metrics.Spacing.small) {
                SoftClockReadout(parts: ClockText.parts(date, use24Hour: config.use24Hour),
                                 size: Metrics.clockDigitSize(forHeight: size.height) * 0.74)
                if config.showDate && !config.complications.contains(.date) {
                    Text(ClockText.day(date)).font(Typography.dateLine).foregroundStyle(theme.secondary)
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.horizontal, Metrics.clockFaceInset)
            .padding(.top, top + Metrics.Spacing.extraLarge)

            solarLabels(at: position)
                .padding(.horizontal, Metrics.clockFaceInset + Metrics.Spacing.medium)
                .padding(.top, horizon + Metrics.Spacing.small)
        }
        .frame(width: size.width, height: size.height)
    }

    @ViewBuilder
    private func solarLabels(at position: SolarPosition?) -> some View {
        if !app.hasLocation {
            HStack {
                Text("Sunrise and sunset need your location").foregroundStyle(theme.secondary)
                InstrumentButton("Use Location", icon: "location") { app.enableLocationFromFace() }
            }
            .font(Typography.widgetCaption)
        } else if position == nil {
            Text("Sunrise and sunset unavailable").foregroundStyle(theme.secondary)
        } else if let day = app.solarDay(date), let sunrise = day.sunrise, let sunset = day.sunset {
            HStack {
                event("Sunrise", date: sunrise, icon: "sunrise", alignment: .leading)
                Spacer()
                event("Sunset", date: sunset, icon: "sunset", alignment: .trailing)
            }
        }
    }

    private func event(_ title: String, date: Date, icon: String, alignment: HorizontalAlignment) -> some View {
        VStack(alignment: alignment, spacing: Metrics.Spacing.tight) {
            Label(ClockText.time(date, config: config), systemImage: icon)
                .font(Typography.dateLine)
                .foregroundStyle(theme.ink)
            Text(title).font(Typography.widgetCaption).foregroundStyle(theme.secondary)
        }
        .accessibilityElement(children: .combine)
    }

    private func arcPoint(_ angle: Double, center: CGFloat, width: CGFloat, height: CGFloat, horizon: CGFloat) -> CGPoint {
        CGPoint(x: center + width / 2 * cos(angle), y: horizon - height * sin(angle))
    }
}
