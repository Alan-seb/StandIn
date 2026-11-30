import UIKit

/// Screen brightness owned by the app while it is in the foreground.
///
/// `capture()` remembers the user's system brightness once; `restore()` puts it
/// back when the app leaves the foreground (hard constraint 2).
@MainActor
protocol BrightnessServicing: AnyObject {
    var current: Double { get }
    var original: Double? { get }
    func capture()
    func apply(_ level: Double)
    func restore()
    func clear()
}

/// Uses the active window scene's screen — `UIScreen.main` is deprecated.
@MainActor
final class BrightnessService: BrightnessServicing {
    private(set) var original: Double?

    var current: Double {
        Double(screen?.brightness ?? 1)
    }

    private var screen: UIScreen? {
        let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
        let active = scenes.first { $0.activationState == .foregroundActive }
        return (active ?? scenes.first)?.screen
    }

    func capture() {
        guard original == nil, let screen else { return }
        original = Double(screen.brightness)
    }

    func apply(_ level: Double) {
        guard let screen else { return }
        screen.brightness = CGFloat(min(max(level, 0), 1))
    }

    func restore() {
        guard let original, let screen else { return }
        screen.brightness = CGFloat(original)
    }

    func clear() {
        original = nil
    }
}
