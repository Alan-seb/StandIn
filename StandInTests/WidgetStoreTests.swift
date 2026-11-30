import Observation
import XCTest
@testable import StandIn

final class WidgetStoreTests: XCTestCase {
    @MainActor
    func testCalendarRequestsAccessOnDemandAndIgnoresChangesWhileInactive() async {
        let service = MockCalendar()
        let now = Date.utc("2026-11-29T08:00:00Z")
        let store = CalendarStore(service: service, now: { now })

        store.setActive(true)
        XCTAssertEqual(service.accessRequests, 0)
        XCTAssertEqual(store.access, .notDetermined)

        await store.requestAccess()
        XCTAssertEqual(service.accessRequests, 1)
        XCTAssertEqual(store.access, .denied)

        service.access = .granted
        service.events = [CalendarEvent(
            id: "event", title: "Review", start: now.addingTimeInterval(600),
            end: now.addingTimeInterval(1_200), isAllDay: false
        )]
        service.onChange?()
        XCTAssertEqual(store.events.map(\.title), ["Review"])

        store.setActive(false)
        service.events = []
        service.onChange?()
        XCTAssertEqual(store.events.map(\.title), ["Review"])

        store.setActive(true)
        XCTAssertTrue(store.events.isEmpty)
        store.setActive(false)
    }

    @MainActor
    func testWeatherKeepsOfflineCacheAndHidesItWhenLocationIsRevoked() async {
        let location = MockWidgetLocation()
        location.coordinate = Coordinate(latitude: 0, longitude: 0)
        let cache = MockWeatherCache()
        let cached = PreviewWeatherService.snapshot
        cache.save(cached)
        let store = WeatherStore(
            location: location, service: OfflineWeather(), cache: cache,
            now: { cached.fetchedAt.addingTimeInterval(4 * 3_600) }
        )

        let offline = expectation(description: "Cached weather marked offline")
        withObservationTracking { _ = store.isOffline } onChange: { offline.fulfill() }
        store.setActive(true)
        await fulfillment(of: [offline], timeout: 2)
        XCTAssertEqual(store.snapshot, cached)
        XCTAssertTrue(store.isOffline)

        location.isDenied = true
        store.locationDidChange()
        XCTAssertEqual(store.status, .locationDenied)
        XCTAssertNil(store.snapshot)
        store.setActive(false)
    }

    @MainActor
    func testWeatherCancelsItsInFlightRequestAndIgnoresLocationUpdatesWhileInactive() async {
        let started = expectation(description: "request started")
        let cancelled = expectation(description: "request cancelled")
        let location = MockWidgetLocation()
        let cache = MockWeatherCache()
        let store = WeatherStore(
            location: location,
            service: WaitingWeather(started: started, cancelled: cancelled),
            cache: cache
        )

        store.setActive(true)
        XCTAssertEqual(location.promptRequests, 0)
        store.requestLocation()
        XCTAssertEqual(location.promptRequests, 1)

        location.coordinate = Coordinate(latitude: 0, longitude: 0)
        store.locationDidChange()
        await fulfillment(of: [started], timeout: 2)
        store.setActive(false)
        store.locationDidChange()
        await fulfillment(of: [cancelled], timeout: 2)
        XCTAssertNil(cache.snapshot)

        location.isDenied = true
        store.setActive(true)
        XCTAssertEqual(store.status, .locationDenied)
        store.setActive(false)
    }
}

@MainActor
private final class MockCalendar: CalendarServicing {
    var access: CalendarAccess = .notDetermined
    var onChange: (() -> Void)?
    var events: [CalendarEvent] = []
    private(set) var accessRequests = 0

    func requestAccess() async -> CalendarAccess {
        accessRequests += 1
        access = .denied
        return access
    }

    func upcomingEvents(limit: Int, now: Date) -> [CalendarEvent] {
        Array(events.prefix(limit))
    }
}

@MainActor
private final class MockWidgetLocation: LocationServicing {
    var coordinate: Coordinate?
    var isDenied = false
    var onChange: (() -> Void)?
    private(set) var promptRequests = 0

    func requestOneShot(allowPrompt: Bool) {
        if allowPrompt { promptRequests += 1 }
    }
}

private struct WaitingWeather: WeatherServicing {
    let started: XCTestExpectation
    let cancelled: XCTestExpectation

    func fetch(latitude: Double, longitude: Double, now: Date) async throws -> WeatherSnapshot {
        started.fulfill()
        do {
            try await Task.sleep(for: .seconds(60))
        } catch {
            cancelled.fulfill()
            throw error
        }
        throw WeatherService.Failure.badResponse
    }
}

private final class MockWeatherCache: WeatherCaching {
    private(set) var snapshot: WeatherSnapshot?

    func load() -> WeatherSnapshot? { snapshot }
    func save(_ snapshot: WeatherSnapshot) { self.snapshot = snapshot }
}


private struct OfflineWeather: WeatherServicing {
    func fetch(latitude: Double, longitude: Double, now: Date) async throws -> WeatherSnapshot {
        throw URLError(.notConnectedToInternet)
    }
}
