import UserNotifications

@MainActor
protocol LocalAlertServicing: AnyObject {
    var onEvent: ((String, LocalAlertAction) async -> Void)? { get set }
    func schedule(id: String, title: String, date: Date, isAlarm: Bool, askPermission: Bool) async throws
    func remove(id: String)
    func alarmNotifications() async -> (pending: Set<String>, delivered: Set<String>)
}

@MainActor
final class LocalAlertService: NSObject, LocalAlertServicing, UNUserNotificationCenterDelegate {
    private static let alarmCategory = "standin.alarm"
    private static let snoozeAction = "standin.snooze"
    private static let stopAction = "standin.stop"
    private let center = UNUserNotificationCenter.current()
    var onEvent: ((String, LocalAlertAction) async -> Void)?

    override init() {
        super.init()
        let snooze = UNNotificationAction(identifier: Self.snoozeAction, title: "Snooze")
        let stop = UNNotificationAction(identifier: Self.stopAction, title: "Stop")
        let category = UNNotificationCategory(
            identifier: Self.alarmCategory, actions: [snooze, stop], intentIdentifiers: [],
            options: [.customDismissAction]
        )
        center.setNotificationCategories([category])
        center.delegate = self
    }

    func schedule(id: String, title: String, date: Date, isAlarm: Bool, askPermission: Bool) async throws {
        let authorization = await center.notificationSettings().authorizationStatus
        if authorization == .notDetermined && askPermission {
            let granted = try await center.requestAuthorization(options: [.alert, .sound])
            guard granted else { throw AlertError.permission }
        } else if authorization != .authorized && authorization != .provisional {
            throw AlertError.permission
        }
        try Task.checkCancellation()
        let remaining = date.timeIntervalSinceNow
        guard remaining > 0 else { throw AlertError.pastDate }

        let content = UNMutableNotificationContent()
        content.title = title
        content.sound = .default
        if isAlarm {
            content.categoryIdentifier = Self.alarmCategory
            content.body = "StandIn alarm"
        }
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: max(1, remaining), repeats: false)
        try await center.add(UNNotificationRequest(identifier: id, content: content, trigger: trigger))
    }

    func remove(id: String) {
        center.removePendingNotificationRequests(withIdentifiers: [id])
        center.removeDeliveredNotifications(withIdentifiers: [id])
    }

    func alarmNotifications() async -> (pending: Set<String>, delivered: Set<String>) {
        let pending = await center.pendingNotificationRequests()
        let delivered = await center.deliveredNotifications()
        return (Set(pending.map(\.identifier)), Set(delivered.map { $0.request.identifier }))
    }

    nonisolated func userNotificationCenter(
        _ center: UNUserNotificationCenter, willPresent notification: UNNotification
    ) async -> UNNotificationPresentationOptions {
        await onEvent?(notification.request.identifier, .delivered)
        return [.sound, .list]
    }

    nonisolated func userNotificationCenter(
        _ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse
    ) async {
        let action: LocalAlertAction
        switch response.actionIdentifier {
        case Self.snoozeAction: action = .snooze
        case Self.stopAction, UNNotificationDismissActionIdentifier: action = .stop
        default: action = .delivered
        }
        await onEvent?(response.notification.request.identifier, action)
    }
}
