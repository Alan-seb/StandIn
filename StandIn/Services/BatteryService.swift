import Foundation
import UIKit

/// One battery reading. `level` is `nil` when iOS has not reported one yet.
struct BatterySnapshot: Equatable, Sendable {
    var level: Double?
    var isCharging: Bool

    static let unknown = BatterySnapshot(level: nil, isCharging: false)

    var percentText: String {
        guard let level else { return "—" }
        return "\(Int((level * 100).rounded()))%"
    }

    /// SF Symbols from DESIGN §19.
    var symbolName: String {
        guard let level else { return "battery.0" }
        switch level {
        case ..<0.125: return "battery.0"
        case ..<0.375: return "battery.25"
        case ..<0.625: return "battery.50"
        case ..<0.875: return "battery.75"
        default: return "battery.100"
        }
    }
}

/// Battery readings for the guard and the always-visible indicator (ARCHITECTURE §4).
@MainActor
protocol BatteryServicing: AnyObject {
    var snapshot: BatterySnapshot { get }
    var onChange: ((BatterySnapshot) -> Void)? { get set }
    func startMonitoring()
    func stopMonitoring()
}

/// `UIDevice` battery monitoring, notification-driven (no polling).
@MainActor
final class BatteryService: BatteryServicing {
    var onChange: ((BatterySnapshot) -> Void)?
    private var observers: [NSObjectProtocol] = []

    var snapshot: BatterySnapshot {
        let device = UIDevice.current
        let level = device.batteryLevel >= 0 ? Double(device.batteryLevel) : nil
        let charging = device.batteryState == .charging || device.batteryState == .full
        return BatterySnapshot(level: level, isCharging: charging)
    }

    func startMonitoring() {
        guard observers.isEmpty else { return }
        let device = UIDevice.current
        device.isBatteryMonitoringEnabled = true

        let center = NotificationCenter.default
        let names: [Notification.Name] = [
            UIDevice.batteryLevelDidChangeNotification,
            UIDevice.batteryStateDidChangeNotification
        ]
        observers = names.map { name in
            center.addObserver(forName: name, object: device, queue: .main) { [weak self] _ in
                MainActor.assumeIsolated {
                    self?.notify()
                }
            }
        }
        notify()
    }

    func stopMonitoring() {
        observers.forEach(NotificationCenter.default.removeObserver)
        observers.removeAll()
    }

    private func notify() {
        onChange?(snapshot)
    }
}
