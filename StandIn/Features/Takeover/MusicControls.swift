import SwiftUI

struct MusicControls: View {
    @Environment(AppState.self) private var app

    var prominent = false
    var spaced = false

    var body: some View {
        let playing = app.nowPlaying.playback.isPlaying
        HStack(spacing: Metrics.Spacing.small) {
            InstrumentButton("Previous track", icon: "backward.end.fill", style: .plain,
                             diameter: Metrics.minTouchTarget, iconOnly: true) { app.nowPlaying.skip(by: -1) }
            if spaced { Spacer(minLength: 0) }
            InstrumentButton(playing ? "Pause" : "Play", icon: playing ? "pause.fill" : "play.fill",
                             style: prominent ? .accent : .plain,
                             diameter: prominent ? Metrics.playButtonSize : Metrics.minTouchTarget,
                             iconOnly: true) { app.nowPlaying.togglePlayback() }
            if spaced { Spacer(minLength: 0) }
            InstrumentButton("Next track", icon: "forward.end.fill", style: .plain,
                             diameter: Metrics.minTouchTarget, iconOnly: true) { app.nowPlaying.skip(by: 1) }
        }
    }
}
