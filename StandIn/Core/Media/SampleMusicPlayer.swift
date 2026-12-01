import AVFoundation
import Observation

/// The sample queue is local to the Music page and never replaces the Music app’s queue.
@MainActor
@Observable
final class SampleMusicPlayer: NSObject, AVAudioPlayerDelegate {
    static let titles = ["Daybreak", "Still Water", "Blue Hour", "Quiet Orbit", "Afterglow"]

    private(set) var index = 0
    private(set) var isPlaying = false
    private(set) var repeatsTrack = false
    private(set) var shuffles = false
    private(set) var error: String?
    var volume: Float = 0.8 { didSet { player?.volume = volume } }
    private var player: AVAudioPlayer?
    private var order = Array(titles.indices)
    var track: MusicTrack {
        MusicTrack(title: Self.titles[index], artist: "StandIn", album: "Desk Sessions",
                   duration: player?.duration ?? 12, artwork: nil)
    }
    var elapsed: TimeInterval { player?.currentTime ?? 0 }

    func select(_ index: Int) {
        guard Self.titles.indices.contains(index) else { return }
        player?.stop()
        player = nil
        self.index = index
        isPlaying = false
        guard let url = Bundle.main.url(forResource: "StandInSample\(index + 1)", withExtension: "wav"),
              let player = try? AVAudioPlayer(contentsOf: url) else {
            error = "Couldn’t play this sample."
            return
        }
        player.delegate = self
        player.volume = volume
        self.player = player
        isPlaying = player.play()
        error = isPlaying ? nil : "Couldn’t play this sample."
    }

    func togglePlayback() {
        guard let player else {
            select(index)
            return
        }
        if player.isPlaying {
            player.pause()
            isPlaying = false
        } else {
            isPlaying = player.play()
        }
    }

    func skip(by step: Int) {
        let position = order.firstIndex(of: index) ?? 0
        select(order[(position + step + order.count) % order.count])
    }

    func toggleShuffle() {
        shuffles.toggle()
        order = shuffles ? [index] + Self.titles.indices.filter { $0 != index }.shuffled()
                         : Array(Self.titles.indices)
    }

    func toggleRepeat() { repeatsTrack.toggle() }

    func stop() {
        player?.stop()
        player = nil
        isPlaying = false
    }

    nonisolated func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        Task { @MainActor in
            guard self.player === player else { return }
            if flag && repeatsTrack {
                select(index)
            } else if flag, let position = order.firstIndex(of: index), position + 1 < order.count {
                select(order[position + 1])
            } else {
                stop()
            }
        }
    }
}
