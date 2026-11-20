import SwiftUI

/// Landscape layout metrics (DESIGN §19). All values are points.
///
/// Views reference these names instead of literal numbers so a single change
/// reflows every screen.
enum Metrics {
    /// iPhone 15 landscape reference used by DESIGN §19.
    static let referenceSize = CGSize(width: 852, height: 393)

    /// 8-pt spacing grid (DESIGN §7).
    enum Spacing {
        static let tight: CGFloat = 4
        static let small: CGFloat = 8
        static let medium: CGFloat = 16
        static let large: CGFloat = 24
        static let extraLarge: CGFloat = 40
    }

    /// Outer margin on top of the safe area (DESIGN §19).
    static let outerMargin: CGFloat = 24
    static let widgetGap: CGFloat = 24
    static let widgetCornerRadius: CGFloat = 28
    static let widgetPadding: CGFloat = 20
    static let minTouchTarget: CGFloat = 44
    static let stopButtonSize: CGFloat = 88
    static let pageDotSize: CGFloat = 6
    static let pageDotSpacing: CGFloat = 6
    static let batteryInset: CGFloat = 24
    /// Vertical space reserved for page dots / battery chrome on the Widgets page.
    static let chromeHeight: CGFloat = 72
    /// Burn-in shift range: content moves within ±value points (ARCHITECTURE §3.6).
    static let pixelShiftRange: CGFloat = 3

    /// `min(height − chrome, (width − safe margins − gap) / 2)` (DESIGN §19).
    static func widgetSide(for size: CGSize, safeAreaInsets: EdgeInsets) -> CGFloat {
        let usableWidth = size.width - safeAreaInsets.leading - safeAreaInsets.trailing - outerMargin * 2
        let byHeight = size.height - chromeHeight
        let byWidth = (usableWidth - widgetGap) / 2
        return max(0, min(byHeight, byWidth))
    }

    /// `clamp(40% of height, 120, 190)` for clock numerals (DESIGN §19).
    static func clockDigitSize(forHeight height: CGFloat) -> CGFloat {
        min(max(height * 0.4, 120), 190)
    }
}
