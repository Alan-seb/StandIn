import SwiftUI

struct MusicArtwork: View {
    @Environment(\.theme) private var theme

    let track: MusicTrack
    let side: CGFloat

    var body: some View {
        Group {
            if let artwork = track.artwork {
                Image(uiImage: artwork)
                    .resizable()
                    .scaledToFill()
                    .saturation(theme.isNight ? 0 : 1)
                    .colorMultiply(theme.photoTint ?? Theme.Palette.white)
                    .opacity(theme.isNight ? Theme.Opacity.photoTint : 1)
            } else {
                Image(systemName: "music.note")
                    .font(Typography.widgetIcon)
                    .foregroundStyle(theme.secondary)
            }
        }
        .frame(width: side, height: side)
        .background(theme.background)
        .clipShape(RoundedRectangle(cornerRadius: Metrics.widgetCornerRadius))
        .accessibilityHidden(true)
    }
}
