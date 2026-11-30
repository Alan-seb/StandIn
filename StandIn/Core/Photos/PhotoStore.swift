import Observation
import UIKit

@MainActor
@Observable
final class PhotoStore {
    struct Frame {
        let id: String
        let image: UIImage
    }

    enum Status: Equatable {
        case chooseAlbums, loading, showing, empty, unavailable
    }

    private(set) var access: PhotoLibraryAccess
    private(set) var albums: [PhotoAlbum] = []
    private(set) var frame: Frame?
    private(set) var status: Status = .chooseAlbums

    private let service: PhotoServicing
    private let waitForNextSlide: (Int) async throws -> Void
    private var albumIDs: [String] = []
    private var interval = 30
    private var targetSize: CGSize = .zero
    private var active = false
    private var browsingAlbums = false
    private var isRequestingAccess = false
    private var shuffle: PhotoShuffle?
    private var slideshow: Task<Void, Never>?

    init(
        service: PhotoServicing,
        waitForNextSlide: @escaping (Int) async throws -> Void = {
            try await Task.sleep(for: .seconds($0), tolerance: .milliseconds(200))
        }
    ) {
        self.service = service
        self.waitForNextSlide = waitForNextSlide
        self.access = service.access
        service.onChange = { [weak self] in self?.libraryDidChange() }
    }

    func configure(active: Bool, albumIDs: [String], interval: Int) {
        guard self.active != active || self.albumIDs != albumIDs || self.interval != interval else { return }
        self.active = active
        self.albumIDs = albumIDs
        self.interval = interval
        restart()
    }

    func setTargetSize(_ size: CGSize) {
        let size = CGSize(width: ceil(size.width), height: ceil(size.height))
        guard targetSize != size else { return }
        targetSize = size
        if active { restart() }
    }

    func setBrowsingAlbums(_ browsing: Bool) {
        browsingAlbums = browsing
        if browsing { refreshAlbums() }
    }

    func refreshAlbums() {
        guard browsingAlbums else { return }
        access = service.access
        albums = access.canReadPhotos ? service.albums() : []
    }

    func requestAccess() async {
        guard browsingAlbums, access == .notDetermined, !isRequestingAccess else { return }
        isRequestingAccess = true
        await service.requestAccess()
        isRequestingAccess = false
        libraryDidChange()
    }

    private func libraryDidChange() {
        refreshAlbums()
        if active { restart(onlyIfSelectionChanged: true) }
    }

    private func restart(onlyIfSelectionChanged: Bool = false) {
        let newAccess = active ? service.access : access
        let canLoad = active && newAccess.canReadPhotos && !albumIDs.isEmpty && targetSize.width > 0 && targetSize.height > 0
        let plan = canLoad ? PhotoShuffle(assetIDs: service.assetIDs(in: albumIDs)) : nil

        if onlyIfSelectionChanged, newAccess == access, plan?.assetIDs == shuffle?.assetIDs { return }

        if let slideshow {
            slideshow.cancel()
            service.cancelImageLoad()
        }
        slideshow = nil
        frame = nil
        guard active else { return }

        access = newAccess
        status = .chooseAlbums
        guard let plan else {
            if !access.canReadPhotos || albumIDs.isEmpty { shuffle = nil }
            return
        }
        if plan.assetIDs != shuffle?.assetIDs { shuffle = plan }
        guard let currentShuffle = shuffle, !currentShuffle.assetIDs.isEmpty else {
            status = .empty
            return
        }
        status = .loading
        let targetSize = self.targetSize
        let interval = self.interval
        slideshow = Task { [weak self, service, waitForNextSlide] in
            var cursor = currentShuffle
            while !Task.isCancelled, self != nil {
                var next: Frame?
                var attempted = Set<String>()
                while attempted.count < cursor.assetIDs.count {
                    guard !Task.isCancelled, let id = cursor.nextCandidate() else { return }
                    guard attempted.insert(id).inserted, id != self?.frame?.id else { continue }
                    if let image = await service.image(for: id, targetSize: targetSize) {
                        next = Frame(id: id, image: image)
                        break
                    }
                }
                guard !Task.isCancelled else { return }
                guard let next else {
                    if self?.frame == nil { self?.status = .unavailable }
                    return
                }
                cursor.didShow(next.id)
                self?.shuffle = cursor
                self?.frame = next
                self?.status = .showing
                if cursor.assetIDs.count == 1 { return }
                do {
                    try await waitForNextSlide(interval)
                } catch {
                    return
                }
            }
        }
    }
}
