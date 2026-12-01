import SwiftUI

struct NowPlayingWidget: View {
    @Environment(AppState.self) private var app
    @Environment(\.theme) private var theme

    var body: some View {
        switch app.nowPlaying.access {
        case .notDetermined:
            WidgetMessage(icon: "music.note", title: "Music controls", detail: "Show and control Apple Music playback.",
                          actionTitle: "Turn On") { Task { await app.nowPlaying.requestAccess() } }
        case .denied:
            WidgetMessage(icon: "music.note", title: "Music access is off", detail: "Allow Music access in Settings.",
                          actionTitle: "Open Settings", actionIcon: "gear") { app.openPermissionSettings() }
        case .authorized:
            if let track = app.nowPlaying.playback.track {
                playingCard(track)
            } else {
                WidgetMessage(icon: "music.note", title: "Nothing playing", detail: "Start a track in Apple Music.")
            }
        }
    }

    private func playingCard(_ track: MusicTrack) -> some View {
        VStack(alignment: .leading, spacing: Metrics.Spacing.small) {
            HStack(alignment: .top) {
                MusicArtwork(track: track, side: Metrics.widgetArtworkSide)
                Spacer()
                Label("Music", systemImage: "music.note")
                    .font(Typography.widgetCaption)
                    .foregroundStyle(theme.secondary)
            }
            VStack(alignment: .leading, spacing: Metrics.Spacing.tight) {
                Text(track.title).font(Typography.widgetTitle).lineLimit(2)
                if !track.artist.isEmpty {
                    Text(track.artist)
                        .font(Typography.widgetCaption)
                        .foregroundStyle(theme.secondary)
                        .lineLimit(1)
                }
            }
            .accessibilityElement(children: .combine)

            Spacer(minLength: 0)
            if track.duration.isFinite && track.duration > 0 {
                if app.widgetsAreVisible && app.nowPlaying.playback.isPlaying {
                    TimelineView(.periodic(from: .now, by: app.power.showsSeconds ? 1 : 60)) { _ in
                        progress(track.duration)
                    }
                } else {
                    progress(track.duration)
                }
            }
            MusicControls(prominent: true, spaced: true)
        }
        .foregroundStyle(theme.ink)
        .accessibilityElement(children: .contain)
    }

    private func progress(_ duration: TimeInterval) -> some View {
        let fraction = min(1, max(0, app.nowPlaying.currentPosition() / duration))
        return GeometryReader { geometry in
            Capsule().fill(theme.unlitTick)
                .overlay(alignment: .leading) {
                    Capsule().fill(theme.ink).frame(width: geometry.size.width * fraction)
                }
        }
        .frame(height: Metrics.hairline * 3)
        .accessibilityHidden(true)
    }
}
