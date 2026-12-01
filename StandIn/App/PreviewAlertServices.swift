#if DEBUG
import Foundation

extension AlertServices {
    @MainActor
    static func preview() -> AlertServices {
        AlertServices(alarms: nil, local: PreviewLocalAlerts(), music: PreviewNowPlaying())
    }
}

@MainActor
final class PreviewLocalAlerts: LocalAlertServicing {
    var onEvent: ((String, LocalAlertAction) async -> Void)?
    var pending: Set<String> = []
    var delivered: Set<String> = []

    func schedule(id: String, title: String, date: Date, isAlarm: Bool, askPermission: Bool) async throws {
        pending.insert(id)
    }

    func remove(id: String) {
        pending.remove(id)
        delivered.remove(id)
    }

    func alarmNotifications() async -> (pending: Set<String>, delivered: Set<String>) { (pending, delivered) }
}

@MainActor
final class PreviewNowPlaying: NowPlayingServicing {
    var access = MusicAccess.authorized
    var onChange: ((MusicPlayback) -> Void)?
    var playback = MusicPlayback(
        track: MusicTrack(title: "Morning Light", artist: "River House", album: "First Light", duration: 240, artwork: nil),
        isPlaying: false, elapsed: 78
    )

    func requestAccess() async { access = .authorized }
    func startObserving() { onChange?(playback) }
    func stopObserving() {}

    func togglePlayback() {
        playback.isPlaying.toggle()
        onChange?(playback)
    }

    func skip(by step: Int) {}
}
#endif
