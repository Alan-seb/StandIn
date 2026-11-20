import SwiftUI

/// Type ramp from DESIGN §7 (SF Pro Rounded). Sizes live here, never in views.
enum Typography {
    /// Clock numerals: `clamp(40% of screen height, 120, 190)` (DESIGN §19).
    static func clockDigits(forHeight height: CGFloat) -> Font {
        .system(size: Metrics.clockDigitSize(forHeight: height), weight: .semibold, design: .rounded)
    }

    static let dateLine = Font.system(size: 22, weight: .medium, design: .rounded)
    static let widgetPrimary = Font.system(size: 56, weight: .semibold, design: .rounded)
    static let widgetSecondary = Font.system(size: 18, weight: .regular, design: .rounded)
    static let widgetCaption = Font.system(size: 15, weight: .medium, design: .rounded)
    static let batteryText = Font.system(size: 14, weight: .medium, design: .rounded)
    static let title = Font.system(size: 34, weight: .semibold, design: .rounded)
    static let caption = Font.system(size: 13, weight: .regular, design: .rounded)
}
