import SwiftUI

struct MusicControls: View {
    @Environment(AppState.self) private var app

    var body: some View {
        HStack(spacing: Metrics.Spacing.small) {
            control("Previous track", icon: "backward.end.fill") { app.nowPlaying.skip(by: -1) }
            if app.nowPlaying.playback.isPlaying {
                control("Pause", icon: "pause.fill") { app.nowPlaying.togglePlayback() }
            } else {
                control("Play", icon: "play.fill") { app.nowPlaying.togglePlayback() }
            }
            control("Next track", icon: "forward.end.fill") { app.nowPlaying.skip(by: 1) }
        }
        .buttonStyle(.plain)
        .font(Typography.widgetSecondary)
    }

    private func control(_ label: String, icon: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: icon)
                .frame(width: Metrics.minTouchTarget, height: Metrics.minTouchTarget)
                .contentShape(Rectangle())
        }
        .accessibilityLabel(label)
    }
}
