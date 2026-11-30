import XCTest
@testable import StandIn

@MainActor
final class PowerEngineTests: XCTestCase {
    // MARK: - Fixtures

    private func date(_ hour: Int, _ minute: Int = 0) -> Date {
        var components = DateComponents()
        components.year = 2024
        components.month = 6
        components.day = 21
        components.hour = hour
        components.minute = minute
        return TestCalendar.utc.date(from: components)!
    }

    private func makeEngine(
        policy: PowerPolicy = PowerPolicy(),
        batteryLevel: Double? = 0.8,
        charging: Bool = false,
        brightnessLevel: Double = 0.8,
        solarDay: SolarDay? = nil,
        startAt: Date
    ) -> (PowerEngine, Mocks) {
        let mocks = Mocks()
        mocks.clock.now = startAt
        mocks.battery.snapshot = BatterySnapshot(level: batteryLevel, isCharging: charging)
        mocks.brightness.current = brightnessLevel
        let engine = PowerEngine(
            policy: policy,
            batteryService: mocks.battery,
            brightness: mocks.brightness,
            screenAwake: mocks.screenAwake,
            solarDayProvider: { _ in solarDay },
            calendar: TestCalendar.utc,
            now: { mocks.clock.now },
            schedulesAutomatically: false
        )
        return (engine, mocks)
    }

    // MARK: - Active / Dimmed

    func testIdleDimsThenTapCycles() {
        let start = date(12)
        let (engine, mocks) = makeEngine(startAt: start)
        engine.start()

        XCTAssertEqual(engine.state, .active)
        XCTAssertEqual(mocks.brightness.current, 0.8, accuracy: 0.001)

        mocks.clock.now = start.addingTimeInterval(121)
        engine.evaluate()

        XCTAssertEqual(engine.state, .dimmed)
        XCTAssertEqual(mocks.brightness.current, PowerLevels.dimmed, accuracy: 0.001)

        engine.handleInteraction()
        XCTAssertEqual(engine.state, .active)

        engine.handleInteraction()
        XCTAssertEqual(engine.state, .dimmed)
    }

    func testInteractionBeforeDeadlineKeepsActive() {
        let start = date(12)
        let (engine, mocks) = makeEngine(startAt: start)
        engine.start()

        mocks.clock.now = start.addingTimeInterval(60)
        engine.handleInteraction()
        XCTAssertEqual(engine.state, .dimmed)

        engine.handleInteraction()
        XCTAssertEqual(engine.state, .active)

        mocks.clock.now = start.addingTimeInterval(150)
        engine.evaluate()
        XCTAssertEqual(engine.state, .active, "Interaction reset the idle deadline")
    }

    func testPreferredBrightnessIsAppliedWhenActive() {
        let (engine, mocks) = makeEngine(
            policy: PowerPolicy(preferredBrightness: 0.45),
            startAt: date(12)
        )
        engine.start()

        XCTAssertEqual(mocks.brightness.current, 0.45, accuracy: 0.001)
    }

    func testTakeoverWakesSleepingScreenAtDimBrightness() {
        let start = date(12)
        let (engine, mocks) = makeEngine(policy: PowerPolicy(autoOffMinutes: 15), startAt: start)
        engine.start()
        mocks.clock.now = start.addingTimeInterval(15 * 60)
        engine.evaluate()
        XCTAssertTrue(engine.isSleeping)
        XCTAssertEqual(mocks.brightness.current, PowerLevels.sleeping)

        engine.wakeForTakeover()
        XCTAssertEqual(engine.state, .dimmed)
        XCTAssertEqual(mocks.brightness.current, PowerLevels.dimmed, accuracy: 0.001)
        engine.stop()
    }

    func testStopRestoresBrightnessAndAwakeFlag() {
        let (engine, mocks) = makeEngine(startAt: date(12))
        engine.start()
        engine.handleInteraction()
        XCTAssertEqual(engine.state, .dimmed)

        engine.stop()

        XCTAssertEqual(mocks.brightness.current, 0.8, accuracy: 0.001)
        XCTAssertFalse(mocks.screenAwake.isAwake)
        XCTAssertFalse(mocks.battery.isMonitoring)
        XCTAssertFalse(engine.isRunning)
    }

    // MARK: - Night

    func testManualNightOverrideUsesConfiguredBrightnessAndReturnsToSchedule() {
        let (engine, mocks) = makeEngine(
            policy: PowerPolicy(nightSchedule: NightSchedule(mode: .off), nightBrightness: 0.05),
            startAt: date(12)
        )
        engine.start()
        engine.toggleNightOverride()
        XCTAssertEqual(engine.state, .night)
        XCTAssertEqual(mocks.brightness.current, 0.05, accuracy: 0.001)
        engine.clearNightOverride()
        XCTAssertEqual(engine.state, .active)
        XCTAssertNil(engine.nightOverride)
        engine.stop()
    }

    func testFixedWindowEntersNightAndTapStays() {
        let policy = PowerPolicy(
            nightSchedule: NightSchedule(mode: .fixed, startMinutes: 22 * 60, endMinutes: 7 * 60)
        )
        let (engine, mocks) = makeEngine(policy: policy, startAt: date(23))
        engine.start()

        XCTAssertEqual(engine.state, .night)
        XCTAssertEqual(mocks.brightness.current, PowerLevels.night, accuracy: 0.001)

        engine.handleInteraction()
        XCTAssertEqual(engine.state, .night, "Taps never leave Night mode")

        mocks.clock.now = date(7, 1)
        engine.evaluate()
        XCTAssertEqual(engine.state, .active)
    }

    func testNightWinsOverDimming() {
        let policy = PowerPolicy(
            dimAfterSeconds: 30,
            nightSchedule: NightSchedule(mode: .fixed, startMinutes: 18 * 60, endMinutes: 6 * 60)
        )
        let (engine, mocks) = makeEngine(policy: policy, startAt: date(19))
        engine.start()

        mocks.clock.now = date(19, 5)
        engine.evaluate()

        XCTAssertEqual(engine.state, .night)
    }

    func testSolarNightUsesProvider() {
        let solar = SolarDay(sunrise: date(4, 43), sunset: date(21, 21))
        let (engine, mocks) = makeEngine(
            policy: PowerPolicy(nightSchedule: NightSchedule(mode: .sunsetSunrise)),
            solarDay: solar,
            startAt: date(22)
        )
        engine.start()
        XCTAssertEqual(engine.state, .night)

        mocks.clock.now = date(12)
        engine.evaluate()
        XCTAssertEqual(engine.state, .active)

        mocks.clock.now = date(2)
        engine.evaluate()
        XCTAssertEqual(engine.state, .night)
    }

    func testSolarNightFallsBackToFixedHoursWithoutData() {
        let (engine, _) = makeEngine(
            policy: PowerPolicy(nightSchedule: NightSchedule(mode: .sunsetSunrise)),
            solarDay: nil,
            startAt: date(23)
        )
        engine.start()

        XCTAssertEqual(engine.state, .night)

        engine.stop()
        let (dayEngine, _) = makeEngine(
            policy: PowerPolicy(nightSchedule: NightSchedule(mode: .sunsetSunrise)),
            startAt: date(12)
        )
        dayEngine.start()
        XCTAssertEqual(dayEngine.state, .active)
    }

    // MARK: - Battery Guard

    func testBatteryGuardWarnsThenSleeps() {
        let start = date(12)
        let (engine, mocks) = makeEngine(batteryLevel: 0.15, startAt: start)
        engine.start()

        XCTAssertTrue(engine.isGuardWarningActive)
        XCTAssertEqual(engine.state, .active)

        mocks.clock.now = start.addingTimeInterval(PowerLevels.guardWarningSeconds)
        engine.evaluate()

        XCTAssertEqual(engine.state, .sleeping)
        XCTAssertEqual(engine.sleepReason, .batteryGuard)
        XCTAssertFalse(engine.isGuardWarningActive)
        XCTAssertEqual(mocks.brightness.current, 0, accuracy: 0.001)
        XCTAssertFalse(mocks.battery.isMonitoring)
    }

    func testBatteryGuardIgnoredWhileCharging() {
        let (engine, mocks) = makeEngine(
            policy: PowerPolicy(dimAfterSeconds: 600),
            batteryLevel: 0.05,
            charging: true,
            startAt: date(12)
        )
        engine.start()

        mocks.clock.now = date(12, 5)
        engine.evaluate()

        XCTAssertEqual(engine.state, .active, "The guard never sleeps while charging")
        XCTAssertFalse(engine.isGuardWarningActive)
        XCTAssertFalse(engine.isSleeping)
    }

    func testBatteryGuardRecoversWhenPluggedIn() {
        let start = date(12)
        let (engine, mocks) = makeEngine(batteryLevel: 0.10, startAt: start)
        engine.start()
        XCTAssertTrue(engine.isGuardWarningActive)

        mocks.battery.snapshot = BatterySnapshot(level: 0.10, isCharging: true)
        mocks.clock.now = start.addingTimeInterval(20)
        engine.evaluate()

        XCTAssertFalse(engine.isGuardWarningActive)
        XCTAssertEqual(engine.state, .active)
    }

    // MARK: - Auto-Off

    func testAutoOffSleepsFromSessionStartAndWakeResetsIt() {
        let start = date(12)
        let (engine, mocks) = makeEngine(policy: PowerPolicy(autoOffMinutes: 60), startAt: start)
        engine.start()

        mocks.clock.now = start.addingTimeInterval(60 * 60 - 1)
        engine.evaluate()
        XCTAssertNotEqual(engine.state, .sleeping)

        mocks.clock.now = start.addingTimeInterval(60 * 60)
        engine.evaluate()
        XCTAssertEqual(engine.state, .sleeping)
        XCTAssertEqual(engine.sleepReason, .autoOff)

        mocks.clock.now = start.addingTimeInterval(60 * 60 + 30)
        engine.handleInteraction()
        XCTAssertEqual(engine.state, .active)

        mocks.clock.now = start.addingTimeInterval(60 * 60 + 30 + 59 * 60)
        engine.evaluate()
        XCTAssertFalse(engine.isSleeping, "Auto-off counts from the wake, not the first launch")
    }

    // MARK: - Low Power Mode

    func testLowPowerModeCapsBrightnessAndHidesSecondsWithoutChangingState() {
        let (engine, mocks) = makeEngine(startAt: date(12))
        engine.start()
        XCTAssertTrue(engine.showsSeconds)

        engine.setLowPowerMode(true)

        XCTAssertEqual(engine.state, .active)
        XCTAssertEqual(mocks.brightness.current, PowerLevels.dimmed, accuracy: 0.001)
        XCTAssertFalse(engine.showsSeconds)

        engine.setLowPowerMode(false)
        XCTAssertEqual(mocks.brightness.current, 0.8, accuracy: 0.001)
        XCTAssertTrue(engine.showsSeconds)
    }

    // MARK: - Sleeping

    func testSleepingAppliesNoBrightnessAndIgnoresDeferredWork() {
        let start = date(12)
        let (engine, mocks) = makeEngine(policy: PowerPolicy(autoOffMinutes: 30), startAt: start)
        engine.start()
        mocks.clock.now = start.addingTimeInterval(30 * 60)
        engine.evaluate()
        XCTAssertEqual(engine.state, .sleeping)

        engine.evaluate()
        XCTAssertEqual(engine.state, .sleeping)
        XCTAssertEqual(mocks.brightness.current, 0, accuracy: 0.001)
    }

    // MARK: - Settings changes

    func testApplyingSettingsUpdatesPolicyWithoutRestarting() {
        let (engine, _) = makeEngine(startAt: date(12))
        engine.start()

        var settings = AppSettings.standard
        settings.nightSchedule = NightSchedule(mode: .fixed, startMinutes: 11 * 60, endMinutes: 13 * 60)
        engine.apply(settings)

        XCTAssertEqual(engine.state, .night)
    }
}

// MARK: - Mocks

@MainActor
final class Mocks {
    let battery = MockBatteryService()
    let brightness = MockBrightnessService()
    let screenAwake = MockScreenAwakeService()
    var clock = TestClock(.distantPast)
}

final class TestClock {
    var now: Date
    init(_ now: Date) { self.now = now }
}

@MainActor
final class MockBatteryService: BatteryServicing {
    var snapshot = BatterySnapshot(level: 0.8, isCharging: false)
    var onChange: ((BatterySnapshot) -> Void)?
    private(set) var isMonitoring = false

    func startMonitoring() {
        isMonitoring = true
        onChange?(snapshot)
    }

    func stopMonitoring() {
        isMonitoring = false
    }
}

@MainActor
final class MockBrightnessService: BrightnessServicing {
    var current: Double = 0.8
    private(set) var original: Double?

    func capture() {
        if original == nil { original = current }
    }

    func apply(_ level: Double) {
        current = level
    }

    func restore() {
        if let original { current = original }
    }

    func clear() {
        original = nil
    }
}

@MainActor
final class MockScreenAwakeService: ScreenAwakeServicing {
    private(set) var isAwake = false
    private(set) var acquireCount = 0

    func acquire() {
        isAwake = true
        acquireCount += 1
    }

    func release() {
        isAwake = false
    }
}
