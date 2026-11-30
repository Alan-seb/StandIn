import SwiftUI

struct NowPlayingWidget: View {
    @Environment(AppState.self) private var app
    @Environment(\.theme) private var theme

    var body: some View {
        switch app.nowPlaying.access {
        case .notDetermined:
            WidgetMessage(
                icon: "music.note", title: "Now Playing", detail: "Show and control Apple Music playback.",
                actionTitle: "Allow Music access"
            ) { Task { await app.nowPlaying.requestAccess() } }
        case .denied:
            WidgetMessage(
                icon: "music.note", title: "Music access is off", detail: "Allow Music access in Settings.",
                actionTitle: "Settings", actionIcon: "gear"
            ) { app.openPermissionSettings() }
        case .authorized:
            if let track = app.nowPlaying.playback.track {
                VStack(spacing: Metrics.Spacing.tight) {
                    MusicArtwork(track: track, side: Metrics.widgetArtworkSide)
                    VStack(spacing: Metrics.Spacing.tight) {
                        Text(track.title).font(Typography.widgetTitle).lineLimit(1)
                        if !track.artist.isEmpty {
                            Text(track.artist)
                                .font(Typography.widgetCaption)
                                .foregroundStyle(theme.secondary)
                                .lineLimit(1)
                        }
                    }
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(
                        track.artist.isEmpty ? "Now Playing, \(track.title)" : "Now Playing, \(track.title), \(track.artist)"
                    )
                    .accessibilityValue(app.nowPlaying.playback.isPlaying ? "Playing" : "Paused")
                    MusicControls()
                }
                .accessibilityElement(children: .contain)
            } else {
                WidgetMessage(icon: "music.note", title: "Now Playing", detail: "Play something in Apple Music.")
            }
        }
    }
}
