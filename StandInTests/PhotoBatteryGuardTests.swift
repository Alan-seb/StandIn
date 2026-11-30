import XCTest
@testable import StandIn

@MainActor
final class PhotoBatteryGuardTests: XCTestCase {
    func testWarningReturnsFromPhotosToClockBeforeSleeping() {
        let battery = PhotoTestBattery()
        let app = AppState(
            settingsStore: .preview(AppSettings(
                nightSchedule: NightSchedule(mode: .off), lastPage: SettingsLimits.photosPage, hasCompletedOnboarding: true
            )),
            location: LocationService(),
            battery: battery,
            brightness: PhotoTestBrightness(),
            screenAwake: PhotoTestAwake(),
            calendarService: PreviewCalendarService(),
            weatherService: PreviewWeatherService(),
            weatherCache: PreviewWeatherCache(),
            photoService: PreviewPhotoService(),
            alertServices: .preview()
        )
        app.start()
        defer { app.stop() }
        XCTAssertTrue(app.photosAreVisible)

        battery.snapshot.level = 0.19
        battery.onChange?(battery.snapshot)
        XCTAssertTrue(app.power.isGuardWarningActive)
        XCTAssertFalse(app.power.isSleeping)
        XCTAssertEqual(app.page, SettingsLimits.defaultPage)
        XCTAssertFalse(app.photosAreVisible)

        app.pageChanged(to: SettingsLimits.photosPage)
        XCTAssertEqual(app.page, SettingsLimits.defaultPage)

        app.power.evaluate(at: .now.addingTimeInterval(PowerLevels.guardWarningSeconds + 1))
        XCTAssertTrue(app.power.isSleeping)
        XCTAssertEqual(app.page, SettingsLimits.defaultPage)
    }
}

@MainActor
private final class PhotoTestBattery: BatteryServicing {
    var snapshot = BatterySnapshot(level: 0.8, isCharging: false)
    var onChange: ((BatterySnapshot) -> Void)?
    func startMonitoring() {}
    func stopMonitoring() {}
}

@MainActor
private final class PhotoTestBrightness: BrightnessServicing {
    let current = 0.7
    let original: Double? = 0.7
    func capture() {}
    func apply(_ level: Double) {}
    func restore() {}
    func clear() {}
}

@MainActor
private final class PhotoTestAwake: ScreenAwakeServicing {
    var isAwake = false
    func acquire() { isAwake = true }
    func release() { isAwake = false }
}
