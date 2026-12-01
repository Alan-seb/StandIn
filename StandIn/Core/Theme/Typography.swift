import SwiftUI

/// Type ramp from DESIGN §7 (SF Pro Rounded). Sizes live here, never in views.
enum Typography {
    /// Clock numerals: `clamp(40% of screen height, 120, 190)` (DESIGN §19).
    static func clockDigits(forHeight height: CGFloat) -> Font {
        .system(size: Metrics.clockDigitSize(forHeight: height), weight: .semibold, design: .rounded)
    }

    static let dateLine = Font.system(.title3).weight(.semibold)
    static let takeoverTime = Font.system(size: 128, weight: .semibold, design: .rounded).monospacedDigit()
    static let cardReadout = Font.system(size: 54, weight: .semibold, design: .rounded).monospacedDigit()
    static let widgetPrimary = Font.system(size: 54, weight: .semibold, design: .rounded)
    static let widgetIcon = Font.system(size: Metrics.widgetGlyph)
    static let widgetDisplay = Font.system(size: 84, weight: .semibold, design: .rounded)
    static let widgetSecondary = Font.system(.body, design: .rounded)
    static let widgetCaption = Font.system(.subheadline, design: .rounded).weight(.medium)
    static let widgetTitle = Font.system(.title3, design: .rounded).weight(.medium)
    /// Ring digits: monospaced so a running timer does not jitter (DESIGN §13).
    static let widgetDial = Font.system(size: 30, weight: .semibold, design: .rounded).monospacedDigit()
    static let batteryText = Font.system(size: 14, weight: .medium, design: .rounded)
    static let title = Font.system(.largeTitle, design: .rounded).weight(.semibold)
    static let caption = Font.system(.footnote, design: .rounded)
    static let footnote = Font.system(.caption, design: .rounded)
}
