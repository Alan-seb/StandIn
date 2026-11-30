import Foundation
import Observation

@MainActor
@Observable
final class CalendarStore {
    private(set) var access: CalendarAccess
    private(set) var events: [CalendarEvent] = []

    private let service: CalendarServicing
    private let now: () -> Date
    private var active = false
    private var isRequestingAccess = false
    private var deadlineTask: Task<Void, Never>?

    init(service: CalendarServicing, now: @escaping () -> Date = Date.init) {
        self.service = service
        self.now = now
        self.access = service.access
        service.onChange = { [weak self] in self?.refresh() }
    }

    func setActive(_ active: Bool) {
        guard self.active != active else { return }
        self.active = active
        if active {
            refresh()
        } else {
            deadlineTask?.cancel()
            deadlineTask = nil
        }
    }

    func requestAccess() async {
        guard active, access == .notDetermined, !isRequestingAccess else { return }
        isRequestingAccess = true
        _ = await service.requestAccess()
        isRequestingAccess = false
        refresh()
    }

    func refresh() {
        guard active else { return }
        deadlineTask?.cancel()
        let date = now()
        access = service.access
        events = access == .granted ? service.upcomingEvents(limit: 2, now: date) : []
        guard access == .granted else { return }

        let midnight = Calendar.current.dateInterval(of: .day, for: date)?.end
        let nextEnd = events.map(\.end).filter { $0 > date }.min()
        guard let deadline = [midnight, nextEnd].compactMap({ $0 }).min() else { return }
        deadlineTask = Task { [weak self] in
            try? await Task.sleep(for: .seconds(deadline.timeIntervalSince(date)))
            guard !Task.isCancelled else { return }
            self?.refresh()
        }
    }
}
