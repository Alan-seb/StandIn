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
    static let musicLauncherWidth: CGFloat = 44
    static let musicTickCount = 60
    static let widgetGap: CGFloat = 24
    static let widgetCornerRadius: CGFloat = 28
    static let widgetPadding: CGFloat = 20
    static let minTouchTarget: CGFloat = 44
    static let stopButtonSize: CGFloat = 88
    static let pageDotSize: CGFloat = 6
    static let pageDotSpacing: CGFloat = 6
    static let settingsPullDistance: CGFloat = 24
    static let grabberWidth: CGFloat = 44
    static let grabberHeight: CGFloat = 5
    static let swatchSize: CGFloat = 28
    static let swatchRing: CGFloat = 2
    static let hairline: CGFloat = 1
    static let placeholderGlyph: CGFloat = 44
    static let batteryInset: CGFloat = 24
    static let musicArtworkPixels = CGSize(width: 384, height: 384)
    static let takeoverArtworkSide: CGFloat = 188
    static let widgetArtworkSide: CGFloat = 94
    static let takeoverSwipeDistance: CGFloat = 48
    static let clockFaceInset: CGFloat = 66
    static let clockVersionSwipe: CGFloat = 42
    static let analogSizeRatio: CGFloat = 0.68
    static let analogMajorTickRatio: CGFloat = 0.90
    static let analogMinorTickRatio: CGFloat = 0.96
    static let analogNumeralRatio: CGFloat = 0.77
    static let analogHourRatio: CGFloat = 0.53
    static let analogMinuteRatio: CGFloat = 0.72
    static let analogSecondRatio: CGFloat = 0.85
    static let analogHourWidth: CGFloat = 5
    static let analogMinuteWidth: CGFloat = 3
    static let solarArcWidthRatio: CGFloat = 0.72
    static let solarArcHeightRatio: CGFloat = 0.40
    static let floatHorizontalRatio: CGFloat = 0.10
    static let floatVerticalRatio: CGFloat = 0.12
    static let floatTextWidthRatio: CGFloat = 0.75
    static let photoBlurRadius: CGFloat = 28
    static let nextAlarmBottomInset: CGFloat = 52
    static let photoOverlayBottomInset: CGFloat = 56
    static let photoOverlayTrailingInset: CGFloat = 72
    static let photoChromeGradientHeight: CGFloat = 96
    /// Vertical space reserved for page dots / battery chrome on the Widgets page.
    static let chromeHeight: CGFloat = 72

    // MARK: - Smart Stack (DESIGN §13)

    static let stackDotSize: CGFloat = 5
    static let stackDotSpacing: CGFloat = 7
    /// Vertical drag distance that counts as a stack swipe.
    static let stackSwipeThreshold: CGFloat = 40
    static let widgetRingDiameter: CGFloat = 132
    static let widgetRingLineWidth: CGFloat = 10
    static let widgetGlyph: CGFloat = 34
    static let widgetTextScale: CGFloat = 0.5
    static let widgetSparklineHeight: CGFloat = 34
    static let widgetSparklineBarWidth: CGFloat = 6
    static let widgetSparklineGap: CGFloat = 4
    /// Burn-in shift range: content moves within ±value points (ARCHITECTURE §3.6).
    static let pixelShiftRange: CGFloat = 3

    /// `min(height − chrome, (width − safe margins − gap) / 2)` (DESIGN §19).
    static func widgetSide(for size: CGSize, safeAreaInsets: EdgeInsets) -> CGFloat {
        let usableWidth = size.width - safeAreaInsets.leading - safeAreaInsets.trailing - outerMargin * 2
        let byHeight = size.height - chromeHeight
        let byWidth = (usableWidth - musicLauncherWidth - widgetGap * 2) / 2
        return max(0, min(byHeight, byWidth))
    }

    /// `clamp(40% of height, 120, 190)` for clock numerals (DESIGN §19).
    static func clockDigitSize(forHeight height: CGFloat) -> CGFloat {
        min(max(height * 0.4, 120), 190)
    }
}
