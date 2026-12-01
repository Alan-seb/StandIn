import SwiftUI

struct NowPlayingCard: View {
    @Environment(AppState.self) private var app
    @Environment(\.theme) private var theme

    let track: MusicTrack

    var body: some View {
        GeometryReader { geometry in
            let artworkSide = min(geometry.size.height * 0.74, geometry.size.width * 0.39)
            HStack(spacing: Metrics.Spacing.extraLarge) {
                MusicArtwork(track: track, side: artworkSide)
                VStack(alignment: .leading, spacing: Metrics.Spacing.small) {
                    Label("Now Playing", systemImage: "music.note")
                        .font(Typography.widgetCaption)
                        .foregroundStyle(theme.accent)
                    Text(track.title)
                        .font(Typography.title)
                        .lineLimit(2)
                        .accessibilityAddTraits(.isHeader)
                    if !track.artist.isEmpty {
                        Text(track.artist)
                            .font(Typography.dateLine)
                            .foregroundStyle(theme.secondary)
                            .lineLimit(1)
                    }
                    MusicControls(prominent: true)
                        .padding(.top, Metrics.Spacing.small)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .padding(.horizontal, Metrics.outerMargin)
            .overlay(alignment: .topTrailing) {
                InstrumentButton("Dismiss", icon: "chevron.down", style: .plain) { app.nowPlaying.dismiss() }
            }
        }
        .foregroundStyle(theme.ink)
        .contentShape(Rectangle())
        .simultaneousGesture(
            DragGesture(minimumDistance: Metrics.takeoverSwipeDistance)
                .onEnded { value in
                    if value.translation.height >= Metrics.takeoverSwipeDistance,
                       value.translation.height > abs(value.translation.width) {
                        app.nowPlaying.dismiss()
                    }
                }
        )
    }
}

#if DEBUG
#Preview("Now Playing takeover", traits: .landscapeLeft) {
    NowPlayingCard(track: MusicTrack(title: "Low Tide Hours", artist: "Marlow Fen", artwork: UIImage(named: "SampleAlbumCover")))
        .environment(AppState.preview())
        .environment(\.theme, .normal(accent: .orange))
        .background(.black)
}
#endif
