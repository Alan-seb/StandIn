import Foundation
import Observation

@MainActor
@Observable
final class AlarmStore {
    private let settings: SettingsStore
    private let native: AlarmServicing?
    private let local: LocalAlertServicing
    private let now: () -> Date
    private var ringingIDs: Set<UUID> = []
    private var isForeground = false
    private var notificationRevision = 0
    private var foregroundRefresh: Task<Void, Never>?
    private var busyIDs: Set<UUID> = []

    private(set) var isAdding = false
    private(set) var error: String?
    var onRing: (() -> Void)?

    var usesAlarmKit: Bool { native != nil }
    var alarms: [StandInAlarm] { settings.settings.alarms.sorted { $0.date < $1.date } }
    var ringing: StandInAlarm? { alarms.first { ringingIDs.contains($0.id) } }
    var next: StandInAlarm? { alarms.first { $0.date > now() && !ringingIDs.contains($0.id) } }

    init(settings: SettingsStore, native: AlarmServicing?, local: LocalAlertServicing, now: @escaping () -> Date = Date.init) {
        self.settings = settings
        self.native = native
        self.local = local
        self.now = now
        native?.onChange = { [weak self] in self?.refreshNative() }
    }

    func setForeground(_ foreground: Bool) {
        guard foreground != isForeground else { return }
        isForeground = foreground
        if foreground {
            native?.startObserving()
            refreshNative(notify: false)
            if ringing != nil { onRing?() }
            foregroundRefresh = Task { [weak self] in await self?.refreshNotifications() }
        } else {
            foregroundRefresh?.cancel()
            foregroundRefresh = nil
            native?.stopObserving()
        }
    }

    func add(date: Date, title: String) async {
        guard !isAdding else { return }
        isAdding = true
        error = nil
        defer { isAdding = false }

        let title = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let alarm = StandInAlarm(
            date: date, title: title.isEmpty ? "Alarm" : title, delivery: usesAlarmKit ? .alarmKit : .notification
        )
        do {
            try await schedule(alarm, askPermission: true)
            settings.update { $0.alarms.append(alarm) }
            notificationRevision += 1
        } catch {
            report(error)
        }
    }

    func stop(_ alarm: StandInAlarm) {
        guard !busyIDs.contains(alarm.id), alarms.contains(alarm) else { return }
        error = nil
        do {
            try unschedule(alarm)
            replace(alarm, with: nil)
        } catch {
            report(error)
        }
    }

    func snooze(_ alarm: StandInAlarm) async {
        guard alarms.contains(alarm), busyIDs.insert(alarm.id).inserted else { return }
        error = nil
        defer { busyIDs.remove(alarm.id) }
        let delay = TimeInterval(settings.settings.snoozeMinutes * 60)
        let replacement = StandInAlarm(date: now().addingTimeInterval(delay), title: alarm.title, delivery: alarm.delivery)
        do {
            try await schedule(replacement, askPermission: false)
            do {
                try unschedule(alarm)
            } catch {
                try? unschedule(replacement)
                throw error
            }
            replace(alarm, with: replacement)
        } catch {
            report(error)
        }
    }

    func receive(id: String, action: LocalAlertAction) async {
        guard let alarm = alarms.first(where: { $0.delivery == .notification && $0.notificationID == id }) else { return }
        notificationRevision += 1
        switch action {
        case .delivered:
            if ringingIDs.insert(alarm.id).inserted, isForeground { onRing?() }
        case .snooze:
            await snooze(alarm)
        case .stop:
            stop(alarm)
        }
    }

    func clearError() { error = nil }

    private func schedule(_ alarm: StandInAlarm, askPermission: Bool) async throws {
        guard alarm.date > now() else { throw AlertError.pastDate }
        if alarm.delivery == .alarmKit, let native {
            try await native.schedule(alarm, askPermission: askPermission)
        } else {
            try await local.schedule(id: alarm.notificationID, title: alarm.title, date: alarm.date, isAlarm: true, askPermission: askPermission)
        }
    }

    private func unschedule(_ alarm: StandInAlarm) throws {
        if alarm.delivery == .alarmKit, let native {
            try native.remove(alarm.id)
        } else {
            local.remove(id: alarm.notificationID)
        }
    }

    private func replace(_ previous: StandInAlarm, with next: StandInAlarm?) {
        ringingIDs.remove(previous.id)
        settings.update {
            $0.alarms.removeAll { $0.id == previous.id }
            if let next { $0.alarms.append(next) }
        }
        notificationRevision += 1
    }

    private func refreshNative(notify: Bool = true) {
        guard let native, let states = try? native.states() else { return }
        let tracked = alarms.filter { $0.delivery == .alarmKit && !busyIDs.contains($0.id) }
        let newRings = tracked.filter { states[$0.id] == true && !ringingIDs.contains($0.id) }
        let removed = Set(tracked.filter { states[$0.id] == nil }.map(\.id))
        ringingIDs.subtract(tracked.map(\.id))
        ringingIDs.formUnion(tracked.filter { states[$0.id] == true }.map(\.id))
        if !removed.isEmpty {
            settings.update { $0.alarms.removeAll { removed.contains($0.id) } }
        }
        if notify, !newRings.isEmpty, isForeground { onRing?() }
    }

    private func refreshNotifications() async {
        let revision = notificationRevision
        let statuses = await local.alarmNotifications()
        guard !Task.isCancelled, isForeground, revision == notificationRevision else { return }
        let tracked = alarms.filter { $0.delivery == .notification && !busyIDs.contains($0.id) }
        let delivered = tracked.filter { statuses.delivered.contains($0.notificationID) }
        let newRings = delivered.filter { !ringingIDs.contains($0.id) }
        ringingIDs.formUnion(delivered.map(\.id))

        // A notification can briefly disappear from pending before it arrives in delivered.
        let graceDate = now().addingTimeInterval(-5)
        let stale = Set(tracked.filter {
            $0.date < graceDate && !ringingIDs.contains($0.id) &&
                !statuses.pending.contains($0.notificationID) && !statuses.delivered.contains($0.notificationID)
        }.map(\.id))
        if !stale.isEmpty {
            settings.update { $0.alarms.removeAll { stale.contains($0.id) } }
        }
        if !newRings.isEmpty { onRing?() }
    }

    private func report(_ failure: Error) {
        error = (failure as? AlertError)?.errorDescription ?? "The alarm couldn’t be updated. Try again."
    }
}
