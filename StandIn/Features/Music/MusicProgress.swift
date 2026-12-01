import SwiftUI

struct MusicProgress: View {
    @Environment(\.theme) private var theme
    let track: MusicTrack
    let elapsed: TimeInterval
    let playing: Bool
    let diameter: CGFloat

    var body: some View {
        let duration = track.duration.isFinite ? max(0, track.duration) : 0
        let time = elapsed.isFinite ? max(0, elapsed) : 0
        ZStack {
            DialTicks(progress: duration > 0 ? min(1, time / duration) : 0, paused: !playing)
            MusicArtwork(track: track, side: diameter * 0.72)
                .clipShape(Circle())
        }
        .frame(width: diameter, height: diameter)
        .accessibilityHidden(true)
    }
}
