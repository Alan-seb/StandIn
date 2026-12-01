import SwiftUI

struct FaceThumbnail: View {
    @Environment(\.theme) private var theme
    let face: FaceConfig
    let width: CGFloat

    var body: some View {
        let canvas = Metrics.referenceSize
        preview(size: canvas)
            .frame(width: canvas.width, height: canvas.height)
            .scaleEffect(width / canvas.width)
            .frame(width: width, height: width * canvas.height / canvas.width)
            .background(theme.background)
            .clipShape(.rect(cornerRadius: Metrics.Spacing.small))
            .overlay {
                RoundedRectangle(cornerRadius: Metrics.Spacing.small)
                    .strokeBorder(theme.separator, lineWidth: Metrics.hairline)
            }
            .environment(\.theme, .resolved(appearance: theme.appearance, accent: face.color))
            .accessibilityHidden(true)
            .allowsHitTesting(false)
    }

    @ViewBuilder
    private func preview(size: CGSize) -> some View {
        let date = Calendar.current.date(bySettingHour: 10, minute: 42, second: 18, of: .now) ?? .now
        switch face.kind {
        case .digital: DigitalFace(config: face, size: size, date: date, showsSeconds: face.showSeconds && !theme.isNight)
        case .analog: AnalogFace(config: face, date: date, showsSeconds: face.showSeconds && !theme.isNight, size: size)
        case .world: WorldFace(config: face, date: date)
        case .solar: SolarFace(config: face, date: date, size: size)
        case .float: FloatFace(config: face, date: date, size: size, drifting: false)
        }
    }
}
