import SwiftUI

struct NowPlayingCard: View {
    @Environment(AppState.self) private var app
    @Environment(\.theme) private var theme

    let track: MusicTrack

    var body: some View {
        HStack(spacing: Metrics.Spacing.large) {
            MusicArtwork(track: track, side: Metrics.takeoverArtworkSide)
            VStack(alignment: .leading, spacing: Metrics.Spacing.medium) {
                Text(track.title)
                    .font(Typography.title)
                    .lineLimit(2)
                    .accessibilityAddTraits(.isHeader)
                if !track.artist.isEmpty {
                    Text(track.artist)
                        .font(Typography.dateLine)
                        .foregroundStyle(theme.secondary)
                }
                MusicControls()
                DisplayButton("Dismiss") { app.nowPlaying.dismiss() }
                    .font(Typography.widgetCaption)
                    .foregroundStyle(theme.secondary)
            }
        }
        .foregroundStyle(theme.accent)
        .padding(Metrics.outerMargin)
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
#Preview("Now Playing takeover") {
    NowPlayingCard(track: MusicTrack(title: "Daybreak", artist: "Preview Track", artwork: nil))
        .environment(AppState.preview())
}
#endif
