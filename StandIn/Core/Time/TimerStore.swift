import Foundation
import Observation

@MainActor
@Observable
final class TimerStore {
    private static let lastMinute: TimeInterval = 60
    private let alerts: LocalAlertServicing
    private let now: () -> Date
    private var canTick = false
    private var finalMinuteShown = false
    private var alertID: String?
    private var deadline: Task<Void, Never>?
    private var notification: Task<Void, Never>?

    private(set) var countdown: CountdownTimer
    private(set) var showsCard = false

    init(alerts: LocalAlertServicing, countdown: CountdownTimer = CountdownTimer(), now: @escaping () -> Date = Date.init) {
        self.alerts = alerts
        self.countdown = countdown
        self.now = now
    }

    func setCanTick(_ enabled: Bool) {
        guard canTick != enabled else { return }
        canTick = enabled
        if enabled { evaluate() } else { cancelDeadline() }
    }

    func toggle() {
        let date = now()
        clearAlert()
        countdown.toggle(at: date)
        if countdown.isRunning {
            showsCard = true
            finalMinuteShown = false
            scheduleAlert(date: date.addingTimeInterval(countdown.remaining(at: date)))
        }
        evaluate()
    }

    func reset() {
        clearAlert()
        cancelDeadline()
        countdown.reset()
        showsCard = false
        finalMinuteShown = false
    }

    func dismiss() {
        showsCard = false
        if countdown.remaining(at: now()) <= Self.lastMinute { finalMinuteShown = true }
        evaluate()
    }

    func receive(id: String) {
        guard id == alertID else { return }
        evaluate()
    }

    func evaluate() {
        cancelDeadline()
        guard countdown.isRunning else { return }

        let date = now()
        let remaining = countdown.remaining(at: date)
        if remaining <= 0 {
            countdown.finishIfElapsed(at: date)
            showsCard = false
            return
        }
        guard canTick else { return }

        if remaining <= Self.lastMinute, !finalMinuteShown {
            finalMinuteShown = true
            showsCard = true
        }
        let delay = !showsCard && !finalMinuteShown ? remaining - Self.lastMinute : remaining
        deadline = Task { [weak self] in
            do {
                try await Task.sleep(for: .seconds(max(0.01, delay)))
            } catch {
                return
            }
            self?.evaluate()
        }
    }

    private func cancelDeadline() {
        deadline?.cancel()
        deadline = nil
    }

    private func scheduleAlert(date: Date) {
        let id = LocalAlertID.timer(UUID())
        alertID = id
        notification = Task { [alerts] in
            try? await alerts.schedule(id: id, title: "Timer complete", date: date, isAlarm: false, askPermission: true)
            if Task.isCancelled { alerts.remove(id: id) }
        }
    }

    private func clearAlert() {
        notification?.cancel()
        notification = nil
        if let alertID { alerts.remove(id: alertID) }
        alertID = nil
    }
}
