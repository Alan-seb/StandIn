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
                            .foregroundStyle(theme.ink)
                    }
                } else {
                    bars(phase: nil)
                        .foregroundStyle(theme.secondary)
                }
            }
            .frame(width: Metrics.musicLauncherWidth, height: Metrics.musicLauncherHeight)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .foregroundStyle(theme.ink)
        .accessibilityLabel("Open Music")
    }

    private func bars(phase: Double?) -> some View {
        HStack(spacing: 3) {
            ForEach(0..<5) { bar in
                Capsule().frame(width: 3, height: barHeight(bar, phase: phase))
            }
        }
        .accessibilityHidden(true)
    }
    private func barHeight(_ index: Int, phase: Double?) -> CGFloat {
        guard let phase else { return [10, 18, 24, 14, 8][index] }
        let wave = sin(phase + Double(index) * 1.2)
        return 7 + 6.5 * (wave + 1)
    }

}
