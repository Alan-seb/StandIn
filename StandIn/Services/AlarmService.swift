import AlarmKit
import SwiftUI

@MainActor
protocol AlarmServicing: AnyObject {
    var onChange: (() -> Void)? { get set }
    func startObserving()
    func stopObserving()
    func schedule(_ alarm: StandInAlarm, askPermission: Bool) async throws
    func remove(_ id: UUID) throws
    func states() throws -> [UUID: Bool]
}

@available(iOS 26.0, *)
@MainActor
final class AlarmService: AlarmServicing {
    private struct Metadata: AlarmMetadata {}
    private let manager = AlarmManager.shared
    private var observations: Task<Void, Never>?
    var onChange: (() -> Void)?

    func startObserving() {
        guard observations == nil else { return }
        observations = Task { [weak self, manager] in
            for await _ in manager.alarmUpdates {
                guard !Task.isCancelled, let self else { return }
                self.onChange?()
            }
        }
    }

    func stopObserving() {
        observations?.cancel()
        observations = nil
    }

    func schedule(_ alarm: StandInAlarm, askPermission: Bool) async throws {
        if manager.authorizationState == .notDetermined && askPermission {
            guard try await manager.requestAuthorization() == .authorized else { throw AlertError.permission }
        }
        guard manager.authorizationState == .authorized else { throw AlertError.permission }
        guard alarm.date > .now else { throw AlertError.pastDate }

        let title: LocalizedStringResource = "\(alarm.title)"
        let open = AlarmButton(text: "Open", textColor: Theme.Palette.white, systemImageName: "arrow.up.forward.app")
        let alert: AlarmPresentation.Alert
        if #available(iOS 26.1, *) {
            alert = .init(title: title, secondaryButton: open, secondaryButtonBehavior: .custom)
        } else {
            alert = .init(
                title: title,
                stopButton: AlarmButton(text: "Stop", textColor: Theme.Palette.white, systemImageName: "stop.fill"),
                secondaryButton: open,
                secondaryButtonBehavior: .custom
            )
        }
        let attributes = AlarmAttributes(
            presentation: AlarmPresentation(alert: alert), metadata: Metadata(), tintColor: Theme.Palette.orange
        )
        let configuration = AlarmManager.AlarmConfiguration.alarm(
            schedule: .fixed(alarm.date), attributes: attributes, secondaryIntent: OpenAlarmIntent()
        )
        _ = try await manager.schedule(id: alarm.id, configuration: configuration)
    }

    func remove(_ id: UUID) throws {
        guard let current = try manager.alarms.first(where: { $0.id == id }) else { return }
        if current.state == .alerting {
            try manager.stop(id: id)
        } else {
            try manager.cancel(id: id)
        }
    }

    func states() throws -> [UUID: Bool] {
        Dictionary(uniqueKeysWithValues: try manager.alarms.map { ($0.id, $0.state == .alerting) })
    }
}
