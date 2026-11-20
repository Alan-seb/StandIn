import XCTest
@testable import StandIn

@MainActor
final class SettingsStoreTests: XCTestCase {
    func testStoreLoadsPersistedSettingsAndNormalizes() {
        var stored = AppSettings.standard
        stored.batteryGuardPercent = 500
        let persistence = InMemorySettingsPersistence(stored: stored)

        let store = SettingsStore(persistence: persistence)

        XCTAssertEqual(store.settings.batteryGuardPercent, SettingsLimits.batteryGuard.upperBound)
    }

    func testStoreFallsBackToDefaultsWhenNothingIsSaved() {
        let store = SettingsStore(persistence: InMemorySettingsPersistence())

        XCTAssertEqual(store.settings, AppSettings.standard)
    }

    func testUpdatePersistsNormalizedSettings() {
        let persistence = InMemorySettingsPersistence()
        let store = SettingsStore(persistence: persistence)

        store.update {
            $0.batteryGuardPercent = 33
            $0.lastPage = 99
        }

        XCTAssertEqual(store.settings.batteryGuardPercent, 33)
        XCTAssertEqual(store.settings.lastPage, SettingsLimits.pageCount - 1)
        XCTAssertEqual(persistence.stored?.batteryGuardPercent, 33)
        XCTAssertEqual(persistence.stored?.lastPage, SettingsLimits.pageCount - 1)
        XCTAssertEqual(persistence.saveCount, 1)
    }

    func testUpdateWithoutChangesDoesNotWrite() {
        let persistence = InMemorySettingsPersistence()
        let store = SettingsStore(persistence: persistence)

        store.update { _ in }

        XCTAssertEqual(persistence.saveCount, 0)
    }

    func testResetToDefaultsWritesOnce() {
        let persistence = InMemorySettingsPersistence()
        let store = SettingsStore(persistence: persistence)
        store.update { $0.motionWake = true }

        store.resetToDefaults()

        XCTAssertEqual(store.settings, AppSettings.standard)
        XCTAssertEqual(persistence.stored?.motionWake, false)
        XCTAssertEqual(persistence.saveCount, 2)
    }
}
