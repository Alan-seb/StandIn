import SwiftUI

struct TakeoverView: View {
    @Environment(AppState.self) private var app
    @Environment(\.theme) private var theme

    let takeover: Takeover

    var body: some View {
        ZStack {
            theme.background.ignoresSafeArea()
            switch takeover {
            case .alarm:
                if let alarm = app.alarms.ringing { AlarmCard(alarm: alarm) }
            case .timer:
                TimerCard()
            case .nowPlaying:
                if let track = app.nowPlaying.cardTrack {
                    NowPlayingCard(track: track)
                }
            }
        }
        .padding(Metrics.Spacing.small)
        .environment(\.theme, .resolved(appearance: theme.appearance, accent: .orange))
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }
}
