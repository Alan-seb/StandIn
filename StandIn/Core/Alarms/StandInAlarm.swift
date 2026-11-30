import Foundation

enum AlarmDelivery: String, Codable, Sendable {
    case alarmKit, notification
}

struct StandInAlarm: Identifiable, Codable, Equatable, Sendable {
    var id = UUID()
    var date: Date
    var title: String
    var delivery: AlarmDelivery

    var notificationID: String { LocalAlertID.alarm(id) }
}

enum LocalAlertID {
    static func alarm(_ id: UUID) -> String { "standin.alarm." + id.uuidString }
    static func timer(_ id: UUID) -> String { "standin.timer." + id.uuidString }
}

enum LocalAlertAction: Sendable {
    case delivered, snooze, stop
}

enum AlertError: LocalizedError {
    case permission, pastDate

    var errorDescription: String? {
        switch self {
        case .permission: return "Allow alerts in Settings to schedule this alarm."
        case .pastDate: return "Choose a time in the future."
        }
    }
}
