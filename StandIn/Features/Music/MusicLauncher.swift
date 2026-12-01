import SwiftUI

struct MusicLauncher: View {
    @Environment(AppState.self) private var app
    @Environment(\.theme) private var theme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Button {
            app.setMusicExpanded(true)
        } label: {
            Group {
                if app.settings.musicControlsEnabled && app.nowPlaying.playback.isPlaying &&
                    app.widgetsAreVisible && app.power.showsSeconds && !theme.isNight && !reduceMotion {
                    TimelineView(.animation(minimumInterval: 0.12)) { context in
                        bars(phase: context.date.timeIntervalSinceReferenceDate * 3)
                    }
                } else {
                    bars(phase: nil)
                }
            }
            .frame(width: Metrics.musicLauncherWidth, height: Metrics.minTouchTarget)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .foregroundStyle(theme.accent)
        .accessibilityLabel("Open Music")
    }

    private func bars(phase: Double?) -> some View {
        HStack(spacing: 2) {
            ForEach(0..<5) { bar in
                Capsule().frame(width: 3, height: barHeight(bar, phase: phase))
            }
        }
        .accessibilityHidden(true)
    }
    private func barHeight(_ index: Int, phase: Double?) -> CGFloat {
        guard let phase else { return [8, 14, 20, 14, 8][index] }
        let wave = sin(phase + Double(index) * 1.2)
        return 7 + 6.5 * (wave + 1)
    }

}
