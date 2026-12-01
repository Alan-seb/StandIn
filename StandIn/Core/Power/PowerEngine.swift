import Foundation
import Observation

/// The heart of "works unplugged" (ARCHITECTURE §3).
///
/// Active → Dimmed on idle, Dimmed → Sleeping on battery guard or auto-off,
/// Night is red-only and scheduled by the fixed window or offline solar times,
/// Sleeping stays pure black and runs no timers until a tap arrives.
/// Brightness and the idle timer are owned here so leaving the foreground
/// always restores both (hard constraint 2).
@MainActor
@Observable
final class PowerEngine {
    private(set) var state: PowerState = .active
    private(set) var isLowPowerMode = false
    private(set) var battery: BatterySnapshot = .unknown
    private(set) var isRunning = false
    private(set) var sleepReason: SleepReason?
    private(set) var isGuardWarningActive = false
    private(set) var nightOverride: Bool?

    /// Called after every state change so the app can stop/start UI timers.
    var onStateChange: ((PowerState) -> Void)?
    var onBatteryGuardWarning: (() -> Void)?
    /// Recomputed by `AppState` whenever location or the day changes.
    var solarDayProvider: SolarDayProvider

    func guardSecondsRemaining(at date: Date) -> Int {
        guard let started = guardWarningStartedAt else { return 0 }
        let remaining = PowerLevels.guardWarningSeconds - max(0, date.timeIntervalSince(started))
        return max(0, Int(remaining.rounded(.up)))
    }

    var isSleeping: Bool { state == .sleeping }
    var currentBrightness: Double { brightness.current }

    /// Seconds may tick only while Active and not in Low Power Mode (ARCHITECTURE §3.4).
    var showsSeconds: Bool { state == .active && !isLowPowerMode }

    var contentOpacity: Double {
        switch state {
        case .active: return 1
        case .dimmed: return PowerLevels.dimmedContentOpacity
        case .night: return PowerLevels.nightContentOpacity
        case .sleeping: return 0
        }
    }

    private(set) var policy: PowerPolicy
    private let batteryService: BatteryServicing
    private let brightness: BrightnessServicing
    private let screenAwake: ScreenAwakeServicing
    private let calendar: Calendar
    private let now: () -> Date
    private let schedulesAutomatically: Bool

    private var sessionStart: Date = .distantPast
    private var lastInteraction: Date = .distantPast
    private var guardWarningStartedAt: Date?
    private var scheduledTask: Task<Void, Never>?

    init(
        policy: PowerPolicy,
        batteryService: BatteryServicing,
        brightness: BrightnessServicing,
        screenAwake: ScreenAwakeServicing,
        solarDayProvider: @escaping SolarDayProvider = { _ in nil },
        calendar: Calendar = .autoupdatingCurrent,
        now: @escaping () -> Date = Date.init,
        schedulesAutomatically: Bool = true
    ) {
        self.policy = policy
        self.batteryService = batteryService
        self.brightness = brightness
        self.screenAwake = screenAwake
        self.solarDayProvider = solarDayProvider
        self.calendar = calendar
        self.now = now
        self.schedulesAutomatically = schedulesAutomatically
    }

    // MARK: - Session lifecycle

    func start() {
        let date = now()
        guard !isRunning else {
            reassertAwake()
            return
        }
        isRunning = true
        sessionStart = date
        lastInteraction = date
        guardWarningStartedAt = nil
        sleepReason = nil
        isGuardWarningActive = false

        screenAwake.acquire()
        brightness.capture()
        batteryService.onChange = { [weak self] snapshot in
            self?.batteryDidChange(snapshot)
        }
        batteryService.startMonitoring()
        battery = batteryService.snapshot
        setLowPowerMode(ProcessInfo.processInfo.isLowPowerModeEnabled)
        state = isNight(at: date) ? .night : .active
        applyBrightness()
        evaluate(at: date)
    }

    /// Restores brightness and the idle timer. Safe to call repeatedly.
    func stop() {
        guard isRunning else { return }
        isRunning = false
        scheduledTask?.cancel()
        scheduledTask = nil
        batteryService.onChange = nil
        batteryService.stopMonitoring()
        brightness.restore()
        brightness.clear()
        screenAwake.release()
        guardWarningStartedAt = nil
        isGuardWarningActive = false
    }

    /// Re-assert after scene changes (MEMORY gotcha: the system can reset it).
    func reassertAwake() {
        guard isRunning else { return }
        screenAwake.acquire()
    }

    // MARK: - Inputs

    /// A tap: wake from black, un-dim, or dim a fully awake screen.
    func handleInteraction() {
        let date = now()
        guard isRunning else { return }
        guard state != .sleeping else {
            wake(at: date)
            return
        }
        lastInteraction = date
        switch state {
        case .active: transition(to: .dimmed)
        case .dimmed: transition(to: isNight(at: date) ? .night : .active)
        case .night, .sleeping: break
        }
        evaluate(at: date)
    }

    /// Surfaces a foreground alert without bringing the display back to full brightness.
    func wakeForTakeover() {
        guard isRunning, state == .sleeping || state == .dimmed else { return }
        let date = now()
        if state == .sleeping {
            sessionStart = date
            sleepReason = nil
            batteryService.startMonitoring()
            battery = batteryService.snapshot
        }
        lastInteraction = date
        let target: PowerState = isNight(at: date) ? .night : .dimmed
        transition(to: target)
        evaluate(at: date)
    }

    func toggleNightOverride() {
        guard isRunning, !isSleeping else { return }
        nightOverride = state != .night
        lastInteraction = now()
        evaluate()
    }

    func clearNightOverride() {
        nightOverride = nil
        evaluate()
    }

    func wakeForMotion() {
        guard state == .dimmed || state == .sleeping else { return }
        handleInteraction()
    }

    func apply(_ settings: AppSettings) {
        if policy.nightSchedule != settings.nightSchedule { nightOverride = nil }
        policy = PowerPolicy(settings: settings)
        if state == .active || state == .night { applyBrightness() }
        evaluate()
    }

    func setLowPowerMode(_ enabled: Bool) {
        guard isLowPowerMode != enabled else { return }
        isLowPowerMode = enabled
        if state == .active { applyBrightness() }
    }

    /// Test/UI hook: recompute now instead of waiting for the scheduled wake.
    func evaluate(at date: Date? = nil) {
        let date = date ?? now()
        guard isRunning else { return }
        battery = batteryService.snapshot

        guard state != .sleeping else {
            scheduledTask?.cancel()
            scheduledTask = nil
            return
        }

        if batteryGuardReached {
            if guardWarningStartedAt == nil {
                guardWarningStartedAt = date
                isGuardWarningActive = true
                onBatteryGuardWarning?()
            }
            if let started = guardWarningStartedAt,
               date.timeIntervalSince(started) >= PowerLevels.guardWarningSeconds {
                sleep(.batteryGuard, at: date)
                return
            }
        } else {
            guardWarningStartedAt = nil
            isGuardWarningActive = false
        }

        if let minutes = policy.autoOffMinutes,
           date.timeIntervalSince(sessionStart) >= Double(minutes) * 60 {
            sleep(.autoOff, at: date)
            return
        }

        let night = isNight(at: date)
        if night, state != .night {
            transition(to: .night)
        } else if !night, state == .night {
            lastInteraction = date
            transition(to: .active)
        } else if state == .active,
                  date.timeIntervalSince(lastInteraction) >= Double(policy.dimAfterSeconds) {
            transition(to: .dimmed)
        }

        scheduleNextEvaluation(at: date)
    }

    // MARK: - Private

    private func isNight(at date: Date) -> Bool {
        nightOverride ?? nightResolver.isActive(at: date)
    }

    private var nightResolver: NightResolver {
        NightResolver(
            schedule: policy.nightSchedule,
            calendar: calendar,
            solarDay: solarDayProvider
        )
    }

    private var batteryGuardReached: Bool {
        guard let level = battery.level, !battery.isCharging else { return false }
        return level * 100 <= Double(policy.batteryGuardPercent)
    }

    private func batteryDidChange(_ snapshot: BatterySnapshot) {
        battery = snapshot
        evaluate()
    }

    private func wake(at date: Date) {
        sessionStart = date
        lastInteraction = date
        sleepReason = nil
        batteryService.startMonitoring()
        battery = batteryService.snapshot
        transition(to: isNight(at: date) ? .night : .active)
        evaluate(at: date)
    }

    private func sleep(_ reason: SleepReason, at date: Date) {
        sleepReason = reason
        guardWarningStartedAt = nil
        isGuardWarningActive = false
        scheduledTask?.cancel()
        scheduledTask = nil
        batteryService.stopMonitoring()
        transition(to: .sleeping)
    }

    private func transition(to newState: PowerState) {
        guard state != newState else { return }
        let waking = state == .sleeping
        state = newState
        applyBrightness(waking: waking)
        onStateChange?(newState)
    }

    private func applyBrightness(waking: Bool = false) {
        let baseline = waking ? (policy.preferredBrightness ?? brightness.original ?? 1) : brightness.current
        switch state {
        case .active:
            if isLowPowerMode {
                brightness.apply(min(baseline, PowerLevels.dimmed))
            } else if let preferred = policy.preferredBrightness {
                brightness.apply(preferred)
            } else {
                brightness.restore()
            }
        case .dimmed:
            brightness.apply(min(baseline, PowerLevels.dimmed))
        case .night:
            brightness.apply(min(policy.preferredBrightness ?? brightness.original ?? baseline, policy.nightBrightness))
        case .sleeping:
            brightness.apply(PowerLevels.sleeping)
        }
    }

    private func scheduleNextEvaluation(at date: Date) {
        scheduledTask?.cancel()
        scheduledTask = nil
        guard schedulesAutomatically, state != .sleeping else { return }
        guard let deadline = nextDeadline(after: date) else { return }
        let delay = max(0.5, deadline.timeIntervalSince(date))
        scheduledTask = Task { [weak self] in
            try? await Task.sleep(for: .seconds(delay))
            guard !Task.isCancelled else { return }
            self?.evaluate()
        }
    }

    private func nextDeadline(after date: Date) -> Date? {
        var candidates: [Date] = []
        let night = isNight(at: date)

        if state == .active, !night {
            candidates.append(lastInteraction.addingTimeInterval(Double(policy.dimAfterSeconds)))
        }
        if let minutes = policy.autoOffMinutes {
            candidates.append(sessionStart.addingTimeInterval(Double(minutes) * 60))
        }
        if let started = guardWarningStartedAt {
            candidates.append(started.addingTimeInterval(PowerLevels.guardWarningSeconds))
        }
        if nightOverride == nil { candidates.append(contentsOf: nightResolver.boundaries(after: date)) }

        return candidates.filter { $0 > date }.min()
    }
}
