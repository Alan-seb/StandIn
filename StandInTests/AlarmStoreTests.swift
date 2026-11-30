import XCTest
@testable import StandIn

@MainActor
final class AlarmStoreTests: XCTestCase {
    private let time = Date.utc("2026-11-29T08:00:00Z")

    func testFallbackAlarmRingsSnoozesAndStops() async throws {
        let settings = SettingsStore.preview()
        let local = PreviewLocalAlerts()
        let store = AlarmStore(settings: settings, native: nil, local: local, now: { self.time })
        var rings = 0
        store.onRing = { rings += 1 }
        store.setForeground(true)
        defer { store.setForeground(false) }

        await store.add(date: time.addingTimeInterval(60), title: "  Wake up  ")
        let alarm = try XCTUnwrap(store.next)
        XCTAssertEqual(alarm.title, "Wake up")
        XCTAssertEqual(alarm.delivery, .notification)
        XCTAssertTrue(local.pending.contains(alarm.notificationID))

        await store.receive(id: alarm.notificationID, action: .delivered)
        await store.receive(id: alarm.notificationID, action: .delivered)
        XCTAssertEqual(rings, 1)
        XCTAssertEqual(store.ringing, alarm)

        await store.receive(id: alarm.notificationID, action: .snooze)
        let snoozed = try XCTUnwrap(store.next)
        XCTAssertEqual(snoozed.date, time.addingTimeInterval(9 * 60))
        XCTAssertNil(store.ringing)
        XCTAssertEqual(settings.settings.alarms, [snoozed])
        XCTAssertEqual(local.pending, [snoozed.notificationID])

        store.stop(snoozed)
        XCTAssertTrue(local.pending.isEmpty)
        XCTAssertTrue(store.alarms.isEmpty)
    }

    func testNativeAlarmTracksSystemStateAndExistingAlarmCanRingOnResume() async throws {
        let native = MockNativeAlarms()
        let store = AlarmStore(settings: .preview(), native: native, local: PreviewLocalAlerts(), now: { self.time })
        var rings = 0
        store.onRing = { rings += 1 }

        await store.add(date: time.addingTimeInterval(30), title: "")
        let scheduled = try XCTUnwrap(store.next)
        XCTAssertEqual(scheduled.delivery, .alarmKit)
        XCTAssertEqual(scheduled.title, "Alarm")

        native.statuses[scheduled.id] = true
        store.setForeground(true)
        XCTAssertEqual(store.ringing, scheduled)
        XCTAssertEqual(rings, 1)

        native.statuses.removeValue(forKey: scheduled.id)
        native.onChange?()
        XCTAssertNil(store.ringing)
        XCTAssertTrue(store.alarms.isEmpty)
        store.setForeground(false)
    }

    func testDeniedSchedulingDoesNotPersistAlarm() async {
        let native = MockNativeAlarms()
        native.denied = true
        let store = AlarmStore(settings: .preview(), native: native, local: PreviewLocalAlerts(), now: { self.time })

        await store.add(date: time.addingTimeInterval(30), title: "Wake up")

        XCTAssertEqual(store.error, AlertError.permission.errorDescription)
        XCTAssertTrue(store.alarms.isEmpty)
    }
}

@MainActor
private final class MockNativeAlarms: AlarmServicing {
    var onChange: (() -> Void)?
    var statuses: [UUID: Bool] = [:]
    var denied = false

    func startObserving() {}
    func stopObserving() {}
    func states() throws -> [UUID: Bool] { statuses }
    func remove(_ id: UUID) throws { statuses.removeValue(forKey: id) }

    func schedule(_ alarm: StandInAlarm, askPermission: Bool) async throws {
        if denied { throw AlertError.permission }
        statuses[alarm.id] = false
    }
}
