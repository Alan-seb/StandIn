import UIKit

/// Owns the keep-awake flag (hard constraint 1) and its restoration (constraint 2).
@MainActor
protocol ScreenAwakeServicing: AnyObject {
    var isAwake: Bool { get }
    /// Idempotent: multiple acquires are safe, one release clears it.
    func acquire()
    func release()
}

/// Thin wrapper over `isIdleTimerDisabled` so the power engine stays testable.
@MainActor
final class ScreenAwakeService: ScreenAwakeServicing {
    var isAwake: Bool { UIApplication.shared.isIdleTimerDisabled }

    func acquire() {
        UIApplication.shared.isIdleTimerDisabled = true
    }

    func release() {
        UIApplication.shared.isIdleTimerDisabled = false
    }
}
