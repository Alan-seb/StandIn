import Foundation
import Observation
import SwiftUI
import UIKit

/// Composition root for the UI (D11).
///
/// Views read `settings`, `theme`, `page` and `power` from here and never touch a
/// service directly. It also owns the 3 s page-dot fade (a one-shot task, never
/// a polling timer).
@MainActor
@Observable
final class AppState {
    let settingsStore: SettingsStore
    let power: PowerEngine
    private let location: LocationServicing
    let weather: WeatherStore
    let calendar: CalendarStore
    let photos: PhotoStore
    let alarms: AlarmStore
    let timer: TimerStore
    let nowPlaying: NowPlayingStore
    let privacy: PrivacyStore

    private(set) var isMusicExpanded = false
    private(set) var page: Int
    private(set) var faceID: UUID
    private(set) var showsPageDots = true
    var countdown: CountdownTimer { timer.countdown }
    private(set) var stopwatch = Stopwatch()
    /// Per-stack cursor/pin state; resetting the app resets the pins.
    private(set) var rotations: [UUID: WidgetRotation] = [:]

    private var pageDotsTask: Task<Void, Never>?
    private var lowPowerObserver: NSObjectProtocol?
    private var settingsArePresented = false

    var settings: AppSettings { settingsStore.settings }
    var hasLocation: Bool { location.coordinate != nil }
    var isLocationDenied: Bool { location.isDenied }
    var privateContentIsLocked: Bool { settings.requireFaceID && !privacy.isUnlocked }
    var clockIsVisible: Bool { power.isRunning && !power.isSleeping && page == SettingsLimits.defaultPage &&
        settings.hasCompletedOnboarding && !settingsArePresented && takeover == nil }
    var widgetsAreVisible: Bool { power.isRunning && !power.isSleeping && page == SettingsLimits.widgetPage &&
        settings.hasCompletedOnboarding && !privateContentIsLocked && !isMusicExpanded &&
        !settingsArePresented && takeover == nil }
    var showsFaceDots: Bool { showsPageDots && page == SettingsLimits.defaultPage }
    var canDriftClock: Bool { clockIsVisible && selectedFace.kind == .float && power.showsSeconds }
    var photosAreVisible: Bool {
        power.isRunning && !power.isSleeping && page == SettingsLimits.photosPage && !settingsArePresented && takeover == nil &&
            settings.hasCompletedOnboarding && !privateContentIsLocked
    }
    var takeover: Takeover? {
        if alarms.ringing != nil { return .alarm }
        if timer.showsCard { return .timer }
        if nowPlaying.showsCard && !privateContentIsLocked { return .nowPlaying }
        return nil
    }

    var pageCount: Int { SettingsLimits.pageCount }

    var selectedFace: FaceConfig {
        settings.clockFaces.first { $0.id == faceID } ?? settings.clockFaces[0]
    }

    var theme: Theme {
        Theme.resolved(appearance: power.state.appearance, accent: selectedFace.color)
    }

    var pixelShiftEnabled: Bool {
        settings.pixelShiftEnabled && power.state != .sleeping
    }

    var preferredBrightnessForSlider: Double {
        settings.preferredBrightness ?? power.currentBrightness
    }

    init(
        settingsStore: SettingsStore,
        location: LocationServicing,
        battery: BatteryServicing,
        brightness: BrightnessServicing,
        screenAwake: ScreenAwakeServicing,
        calendarService: CalendarServicing,
        weatherService: WeatherServicing,
        weatherCache: WeatherCaching,
        photoService: PhotoServicing,
        alertServices: AlertServices,
        privacyServices: PrivacyServices? = nil
    ) {
        self.settingsStore = settingsStore
        self.location = location
        self.weather = WeatherStore(location: location, service: weatherService, cache: weatherCache)
        self.calendar = CalendarStore(service: calendarService)
        self.photos = PhotoStore(service: photoService)
        self.alarms = AlarmStore(settings: settingsStore, native: alertServices.alarms, local: alertServices.local)
        self.timer = TimerStore(alerts: alertServices.local)
        self.nowPlaying = NowPlayingStore(service: alertServices.music)
        self.privacy = PrivacyStore(services: privacyServices ?? .live())
        let initial = settingsStore.settings
        self.page = initial.lastPage
        self.faceID = initial.lastFaceID ?? initial.clockFaces[0].id
        self.power = PowerEngine(
            policy: PowerPolicy(settings: initial),
            batteryService: battery,
            brightness: brightness,
            screenAwake: screenAwake
        )

        power.solarDayProvider = { [weak self] date in self?.solarDay(date) }
        power.onStateChange = { [weak self] state in
            self?.powerStateChanged(state)
        }
        power.onBatteryGuardWarning = { [weak self] in self?.leavePhotosForBatteryGuard() }
        location.onChange = { [weak self] in
            self?.power.evaluate()
            self?.weather.locationDidChange()
        }
        alarms.onRing = { [weak self] in self?.power.wakeForTakeover() }
        nowPlaying.onTakeover = { [weak self] in self?.power.wakeForTakeover() }
        alertServices.local.onEvent = { [weak self] id, action in
            guard let self else { return }
            if id.hasPrefix("standin.timer.") {
                self.timer.receive(id: id)
            } else {
                await self.alarms.receive(id: id, action: action)
            }
        }
        observeLowPowerMode()
    }

    /// Factory instead of default arguments: default arguments are nonisolated
    /// and cannot call `@MainActor` initializers (P1-2).
    static func live() -> AppState {
        AppState(
            settingsStore: SettingsStore(),
            location: LocationService(),
            battery: BatteryService(),
            brightness: BrightnessService(),
            screenAwake: ScreenAwakeService(),
            calendarService: CalendarService(),
            weatherService: WeatherService(),
            weatherCache: FileWeatherCache(),
            photoService: PhotoService(),
            alertServices: .live()
        )
    }

    // The Low Power Mode observer lives for the app's lifetime: `AppState` is the
    // root object, and `deinit` is nonisolated so it cannot touch it safely.

    // MARK: - Lifecycle

    func start() {
        power.apply(settings)
        power.start()
        alarms.setForeground(true)
        requestLocationIfNeeded()
        updatePageActivity()
        revealPageDots()
    }

    /// Restores brightness and the idle timer whenever the app leaves the foreground.
    func stop() {
        power.stop()
        alarms.setForeground(false)
        pageDotsTask?.cancel()
        updatePageActivity()
    }

    func scenePhaseChanged(_ phase: ScenePhase) {
        switch phase {
        case .active:
            start()
            power.reassertAwake()
        case .inactive:
            stop()
        case .background:
            privacy.lock()
            if privateContentIsLocked { isMusicExpanded = false }
            stop()
        @unknown default:
            break
        }
    }

    func systemTimeDidChange() {
        guard power.isRunning, !power.isSleeping else { return }
        power.evaluate()
        calendar.refresh()
        timer.evaluate()
    }

    // MARK: - Interaction

    func handleTap() {
        guard photosAreVisible, power.state != .dimmed else {
            power.handleInteraction()
            return
        }
        guard photos.frame != nil else { return }
        updateSettings { $0.showsPhotoTime.toggle() }
    }

    func setSettingsPresented(_ presented: Bool) {
        settingsArePresented = presented
        if !presented { requestLocationIfNeeded() }
        updatePageActivity()
    }

    private func leavePhotosForBatteryGuard() {
        guard page == SettingsLimits.photosPage else { return }
        pageChanged(to: SettingsLimits.defaultPage)
    }

    func setMusicExpanded(_ expanded: Bool) {
        guard !expanded || widgetsAreVisible else { return }
        isMusicExpanded = expanded
        updatePageActivity()
    }

    func selectPage(_ page: Int) {
        pageChanged(to: page)
    }

    func pageChanged(to newPage: Int) {
        let pageInRange = Swift.min(Swift.max(newPage, 0), pageCount - 1)
        let clamped = pageInRange == SettingsLimits.photosPage && power.isGuardWarningActive
            ? SettingsLimits.defaultPage : pageInRange
        guard clamped != page else { return }
        isMusicExpanded = false
        page = clamped
        settingsStore.update { $0.lastPage = clamped }
        requestLocationIfNeeded()
        updatePageActivity()
        revealPageDots()
    }

    func selectFace(_ id: UUID) {
        guard settings.clockFaces.contains(where: { $0.id == id }) else { return }
        faceID = id
        settingsStore.update { $0.lastFaceID = id }
        requestLocationIfNeeded()
        updatePageActivity()
        revealPageDots()
    }

    func moveFace(by step: Int) {
        let faces = settings.clockFaces
        guard faces.count > 1, let index = faces.firstIndex(where: { $0.id == faceID }) else { return }
        selectFace(faces[(index + step + faces.count) % faces.count].id)
        if settings.haptics { UISelectionFeedbackGenerator().selectionChanged() }
    }

    func addFace(_ face: FaceConfig, activate: Bool = true) {
        guard settings.clockFaces.count < SettingsLimits.maxClockFaces else { return }
        updateSettings {
            $0.clockFaces.append(face)
            if activate { $0.lastFaceID = face.id }
        }
        revealPageDots()
    }

    func removeFace(_ id: UUID) {
        let faces = settings.clockFaces
        guard faces.count > 1, let index = faces.firstIndex(where: { $0.id == id }) else { return }
        updateSettings {
            $0.clockFaces.remove(at: index)
            if $0.lastFaceID == id { $0.lastFaceID = $0.clockFaces[min(index, $0.clockFaces.count - 1)].id }
        }
        revealPageDots()
    }

    // MARK: - Settings

    func updateSettings(_ mutate: (inout AppSettings) -> Void) {
        let previousStacks = settings.stacks
        settingsStore.update(mutate)
        faceID = settings.lastFaceID ?? settings.clockFaces[0].id
        for stack in previousStacks where settings.stacks.first(where: { $0.id == stack.id })?.widgets != stack.widgets {
            rotations.removeValue(forKey: stack.id)
        }
        power.apply(settings)
        requestLocationIfNeeded()
        updatePageActivity()
    }

    func updateSelectedFace(_ mutate: (inout FaceConfig) -> Void) {
        updateFace(faceID, mutate)
    }

    func updateFace(_ id: UUID, _ mutate: (inout FaceConfig) -> Void) {
        updateSettings { settings in
            guard let index = settings.clockFaces.firstIndex(where: { $0.id == id }) else { return }
            mutate(&settings.clockFaces[index])
        }
    }

    func setPreferredBrightness(_ value: Double) {
        updateSettings { $0.preferredBrightness = value }
    }

    func updateStack(_ id: UUID, _ mutate: (inout StackConfig) -> Void) {
        updateSettings {
            guard let index = $0.stacks.firstIndex(where: { $0.id == id }) else { return }
            mutate(&$0.stacks[index])
        }
    }

    func unlockPrivateContent() async -> Bool {
        let authenticated = await privacy.unlock()
        if authenticated { updatePageActivity() }
        return authenticated
    }

    func setFaceIDGate(_ enabled: Bool) async {
        if enabled {
            guard await unlockPrivateContent() else { return }
        }
        updateSettings { $0.requireFaceID = enabled }
        if !enabled { privacy.lock() }
    }

    func solarDay(_ date: Date) -> SolarDay? {
        guard let coordinate = location.coordinate else { return nil }
        return SolarCalculator.solarDay(for: date, latitude: coordinate.latitude, longitude: coordinate.longitude)
    }

    func enableLocationFromFace() {
        if isLocationDenied { openPermissionSettings() } else { enableSolarLocation() }
    }

    func enableClockWeather() {
        if isLocationDenied { openPermissionSettings() } else { weather.requestLocation() }
    }

    // MARK: - Widgets

    func widgetIndex(in stack: StackConfig, at date: Date) -> Int {
        let context = WidgetContext(
            now: date,
            batteryLevel: power.battery.level,
            timerRunning: countdown.isRunning && !countdown.isFinished(at: date),
            timerRemaining: countdown.remaining(at: date),
            nextEventStart: calendar.events.first { $0.start >= date }?.start,
            isMusicPlaying: nowPlaying.playback.isPlaying,
            weatherIsChanging: weather.snapshot?.isChanging(at: date) ?? false
        )
        let rotation = rotations[stack.id] ?? WidgetRotation()
        return rotation.index(in: stack.widgets, context: context, autoRotate: stack.autoRotate, at: date)
    }

    func moveWidget(in stack: StackConfig, by step: Int, from index: Int) {
        guard stack.widgets.count > 1 else { return }
        let next = (index + step + stack.widgets.count) % stack.widgets.count
        rotations[stack.id, default: WidgetRotation()].select(next, at: .now)
        if settings.haptics { UISelectionFeedbackGenerator().selectionChanged() }
    }

    func takeoverDidChange() {
        if takeover != nil { power.wakeForTakeover() }
        updatePageActivity()
    }
    func startOrLapStopwatch(at date: Date) { stopwatch.startOrLap(at: date) }
    func stopOrResetStopwatch(at date: Date) { stopwatch.stopOrReset(at: date) }

    func enableSolarLocation() {
        guard power.isRunning, !power.isSleeping else { return }
        location.requestOneShot(allowPrompt: true)
    }

    func openPermissionSettings() {
        guard let url = URL(string: UIApplication.openSettingsURLString) else { return }
        UIApplication.shared.open(url)
    }

    // MARK: - Private

    private func updatePageActivity() {
        let widgets = settings.stacks.flatMap(\.widgets)
        timer.setCanTick(power.isRunning && !power.isSleeping)
        nowPlaying.setSleeping(power.isSleeping)
        nowPlaying.configure(
            enabled: !privateContentIsLocked && (
                settings.nowPlayingTakeover || widgets.contains(.nowPlaying) ||
                (settings.musicControlsEnabled && page == SettingsLimits.widgetPage)
            ),
            takeoverEnabled: settings.nowPlayingTakeover,
            foreground: power.isRunning && (!power.isSleeping || settings.nowPlayingTakeover)
        )
        let clockUsesWeather = clockIsVisible && !privateContentIsLocked && selectedFace.complications.contains(.weather)
        weather.setActive((widgetsAreVisible && widgets.contains(.weather)) || clockUsesWeather)
        privacy.setMotionEnabled(settings.motionWake && power.isRunning && settings.hasCompletedOnboarding &&
            (power.state == .dimmed || power.isSleeping)) { [weak self] in
                self?.power.wakeForMotion()
        }
        let includesMonth = widgetsAreVisible && widgets.contains(.monthCalendar)
        calendar.setActive(includesMonth || (widgetsAreVisible && widgets.contains(.calendar)), includesMonth: includesMonth)
        photos.configure(
            active: photosAreVisible, albumIDs: settings.photoAlbumIds, interval: settings.photoIntervalSeconds
        )
    }

    private func powerStateChanged(_ state: PowerState) {
        if state == .sleeping {
            isMusicExpanded = false
            pageDotsTask?.cancel()
            pageDotsTask = nil
            showsPageDots = false
        } else {
            requestLocationIfNeeded()
            revealPageDots()
        }
        updatePageActivity()
    }

    /// One-shot 3 s fade (P1-8). Never scheduled while Sleeping.
    private func revealPageDots() {
        pageDotsTask?.cancel()
        pageDotsTask = nil
        guard power.state != .sleeping else {
            showsPageDots = false
            return
        }
        showsPageDots = true
        pageDotsTask = Task { [weak self] in
            try? await Task.sleep(for: .seconds(3))
            guard !Task.isCancelled else { return }
            self?.showsPageDots = false
        }
    }

    private func requestLocationIfNeeded() {
        guard power.isRunning, !power.isSleeping, settings.hasCompletedOnboarding else { return }
        if settings.nightSchedule.mode == .sunsetSunrise || (clockIsVisible && selectedFace.kind == .solar) {
            location.requestOneShot(allowPrompt: false)
        }
    }

    private func observeLowPowerMode() {
        power.setLowPowerMode(ProcessInfo.processInfo.isLowPowerModeEnabled)
        lowPowerObserver = NotificationCenter.default.addObserver(
            forName: .NSProcessInfoPowerStateDidChange,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated {
                self?.power.setLowPowerMode(ProcessInfo.processInfo.isLowPowerModeEnabled)
            }
        }
    }
}

#if DEBUG
extension AppState {
    /// Preview fixtures avoid requesting device permissions.
    static func preview(settings: AppSettings = .standard, nightMode: NightSchedule.Mode = .off) -> AppState {
        var draft = settings
        draft.nightSchedule.mode = nightMode
        draft.hasCompletedOnboarding = true
        return AppState(
            settingsStore: SettingsStore.preview(draft),
            location: PreviewLocationService(),
            battery: PreviewBatteryService(),
            brightness: PreviewBrightnessService(),
            screenAwake: PreviewScreenAwakeService(),
            calendarService: PreviewCalendarService(),
            weatherService: PreviewWeatherService(),
            weatherCache: PreviewWeatherCache(),
            photoService: PreviewPhotoService(),
            alertServices: .preview(),
            privacyServices: .preview()
        )
    }
}

@MainActor private final class PreviewLocationService: LocationServicing {
    var coordinate: Coordinate? = Coordinate(latitude: 37.3349, longitude: -122.0090)
    var isDenied = false
    var onChange: (() -> Void)?
    func requestOneShot(allowPrompt: Bool) {}
}

@MainActor private final class PreviewBatteryService: BatteryServicing {
    var snapshot = BatterySnapshot(level: 0.72, isCharging: false)
    var onChange: ((BatterySnapshot) -> Void)?
    func startMonitoring() {}
    func stopMonitoring() {}
}

@MainActor private final class PreviewBrightnessService: BrightnessServicing {
    var current: Double = 0.6
    private(set) var original: Double?
    func capture() { if original == nil { original = current } }
    func apply(_ level: Double) { current = level }
    func restore() { if let original { current = original } }
    func clear() { original = nil }
}

@MainActor private final class PreviewScreenAwakeService: ScreenAwakeServicing {
    private(set) var isAwake = false
    func acquire() { isAwake = true }
    func release() { isAwake = false }
}
#endif
