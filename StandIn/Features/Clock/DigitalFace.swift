import SwiftUI

struct DigitalFace: View {
    let config: FaceConfig
    let size: CGSize
    let date: Date
    let showsSeconds: Bool

    var body: some View {
        let digits = Metrics.clockDigitSize(forHeight: size.height)
        SoftClockReadout(parts: ClockText.parts(date, use24Hour: config.use24Hour, showsSeconds: showsSeconds), size: digits)
            .frame(maxWidth: .infinity)
            .padding(.horizontal, Metrics.clockFaceInset)
            .position(x: size.width / 2, y: size.height * Metrics.clockCenterRatio)
    }
}
