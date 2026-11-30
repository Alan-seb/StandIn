import Foundation
import Observation

@MainActor
@Observable
final class WeatherStore {
    enum Status: Equatable {
        case idle, loading, ready, locationDenied, failed
    }

    static let refreshInterval: TimeInterval = 30 * 60

    private var cachedSnapshot: WeatherSnapshot?
    var snapshot: WeatherSnapshot? { status == .locationDenied ? nil : cachedSnapshot }
    private(set) var status: Status
    private(set) var isOffline = false

    private let location: LocationServicing
    private let service: WeatherServicing
    private let cache: WeatherCaching
    private let now: () -> Date
    private var active = false
    private var lastAttempt: Date?
    private var refreshTask: Task<Void, Never>?

    init(
        location: LocationServicing,
        service: WeatherServicing,
        cache: WeatherCaching,
        now: @escaping () -> Date = Date.init
    ) {
        self.location = location
        self.service = service
        self.cache = cache
        self.now = now
        let cached = cache.load()
        self.cachedSnapshot = cached
        self.status = location.isDenied ? .locationDenied : (cached == nil ? .idle : .ready)
    }

    func setActive(_ active: Bool) {
        guard self.active != active else { return }
        self.active = active
        if active {
            locationDidChange()
            location.requestOneShot(allowPrompt: false)
        } else {
            cancelRefresh()
        }
    }

    func requestLocation() {
        guard active, !location.isDenied else { return }
        status = .loading
        location.requestOneShot(allowPrompt: true)
    }

    func locationDidChange() {
        guard active else { return }
        if location.isDenied {
            cancelRefresh()
            status = .locationDenied
        } else if let coordinate = location.coordinate {
            if status == .locationDenied { status = cachedSnapshot == nil ? .idle : .ready }
            startRefresh(for: coordinate)
        } else {
            status = cachedSnapshot == nil ? .idle : .ready
        }
    }

    private func cancelRefresh() {
        refreshTask?.cancel()
        refreshTask = nil
        if status == .loading && lastAttempt != nil { status = .failed }
    }

    private func startRefresh(for coordinate: Coordinate) {
        guard refreshTask == nil else { return }
        refreshTask = Task { [weak self] in
            while !Task.isCancelled, let delay = self?.refreshDelay {
                if delay > 0 {
                    try? await Task.sleep(for: .seconds(delay), tolerance: .seconds(5))
                }
                guard !Task.isCancelled else { return }
                await self?.fetch(at: coordinate)
            }
        }
    }

    private var refreshDelay: TimeInterval {
        guard let previous = lastAttempt ?? snapshot?.fetchedAt else { return 0 }
        return max(0, Self.refreshInterval - now().timeIntervalSince(previous))
    }

    private func fetch(at coordinate: Coordinate) async {
        guard active, !Task.isCancelled else { return }
        let current = now()
        lastAttempt = current
        if snapshot == nil { status = .loading }
        do {
            let fresh = try await service.fetch(latitude: coordinate.latitude, longitude: coordinate.longitude, now: current)
            guard !Task.isCancelled else { return }
            cachedSnapshot = fresh
            isOffline = false
            status = .ready
            cache.save(fresh)
        } catch {
            guard !Task.isCancelled else { return }
            isOffline = snapshot != nil
            status = snapshot == nil ? .failed : .ready
        }
    }
}
