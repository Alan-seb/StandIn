import MediaPlayer
import UIKit

enum MusicAccess: Equatable {
    case notDetermined, denied, authorized
}

struct MusicTrack {
    let title: String
    let artist: String
    var album = ""
    var duration: TimeInterval = 0
    let artwork: UIImage?
}

struct MusicPlayback {
    var track: MusicTrack?
    var isPlaying: Bool
    var elapsed: TimeInterval = 0
    var shuffle = false
    var repeatTrack = false
}

@MainActor
protocol NowPlayingServicing: AnyObject {
    var access: MusicAccess { get }
    var onChange: ((MusicPlayback) -> Void)? { get set }
    func requestAccess() async
    func startObserving()
    func stopObserving()
    func togglePlayback()
    func skip(by step: Int)
    func currentPosition() -> TimeInterval?
    func toggleShuffle()
    func toggleRepeat()
}

extension NowPlayingServicing {
    func currentPosition() -> TimeInterval? { nil }
    func toggleShuffle() {}
    func toggleRepeat() {}
}

@MainActor
final class NowPlayingService: NowPlayingServicing {
    private lazy var player = MPMusicPlayerController.systemMusicPlayer
    private var observers: [NSObjectProtocol] = []
    private var artworkID: MPMediaEntityPersistentID?
    private var artwork: UIImage?

    var onChange: ((MusicPlayback) -> Void)?

    var access: MusicAccess {
        switch MPMediaLibrary.authorizationStatus() {
        case .notDetermined: return .notDetermined
        case .authorized: return .authorized
        default: return .denied
        }
    }

    func requestAccess() async {
        guard access == .notDetermined else { return }
        _ = await MPMediaLibrary.requestAuthorization()
    }

    func startObserving() {
        guard access == .authorized else { return }
        if observers.isEmpty {
            observers = [
                .MPMusicPlayerControllerPlaybackStateDidChange,
                .MPMusicPlayerControllerNowPlayingItemDidChange
            ].map { name in
                NotificationCenter.default.addObserver(forName: name, object: player, queue: .main) { [weak self] _ in
                    MainActor.assumeIsolated { self?.publish() }
                }
            }
            player.beginGeneratingPlaybackNotifications()
        }
        publish()
    }

    func stopObserving() {
        guard !observers.isEmpty else { return }
        observers.forEach(NotificationCenter.default.removeObserver)
        observers.removeAll()
        player.endGeneratingPlaybackNotifications()
        artwork = nil
        artworkID = nil
    }

    func togglePlayback() {
        guard access == .authorized else { return }
        if player.playbackState == .playing { player.pause() } else { player.play() }
    }

    func skip(by step: Int) {
        guard access == .authorized else { return }
        if step < 0 { player.skipToPreviousItem() } else { player.skipToNextItem() }
    }

    func currentPosition() -> TimeInterval? {
        guard access == .authorized else { return nil }
        let elapsed = player.currentPlaybackTime
        return elapsed.isFinite && elapsed >= 0 ? elapsed : nil
    }

    func toggleShuffle() {
        guard access == .authorized else { return }
        player.shuffleMode = player.shuffleMode == .songs || player.shuffleMode == .albums ? .off : .songs
        publish()
    }

    func toggleRepeat() {
        guard access == .authorized else { return }
        player.repeatMode = player.repeatMode == .one ? .none : .one
        publish()
    }

    private func publish() {
        guard access == .authorized else {
            onChange?(MusicPlayback(isPlaying: false))
            return
        }
        let item = player.nowPlayingItem
        if artworkID != item?.persistentID {
            artworkID = item?.persistentID
            artwork = item?.artwork?.image(at: Metrics.musicArtworkPixels)
        }
        let track = item.map {
            MusicTrack(
                title: $0.title ?? "Unknown track", artist: $0.artist ?? "",
                album: $0.albumTitle ?? "", duration: $0.playbackDuration, artwork: artwork
            )
        }
        onChange?(MusicPlayback(
            track: track, isPlaying: player.playbackState == .playing, elapsed: currentPosition() ?? 0,
            shuffle: player.shuffleMode == .songs || player.shuffleMode == .albums,
            repeatTrack: player.repeatMode == .one
        ))
    }
}
