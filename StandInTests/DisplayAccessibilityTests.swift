zimport SwiftUI
import UIKit
import XCTest
@testable import StandIn

@MainActor
final class DisplayAccessibilityTests: XCTestCase {
    func testNormalTextPaletteMeetsSevenToOneOnBlack() {
        for token in ColorToken.allCases {
            let theme = Theme.normal(accent: token)
            XCTAssertGreaterThanOrEqual(contrastOnBlack(theme.primary), 7, token.displayName)
            XCTAssertGreaterThanOrEqual(contrastOnBlack(theme.secondary), 7)
        }
    }

    func testNightPaletteUsesOnlyTheRedChannel() throws {
        let theme = Theme.night()
        for color in [theme.primary, theme.secondary, theme.warning, theme.accent, try XCTUnwrap(theme.photoTint)] {
            let rgb = components(color)
            XCTAssertEqual(rgb.green, 0, accuracy: 0.001)
            XCTAssertEqual(rgb.blue, 0, accuracy: 0.001)
        }
        XCTAssertGreaterThanOrEqual(contrastOnBlack(theme.secondary), 4.5)
    }

    private func contrastOnBlack(_ color: Color) -> Double {
        let rgb = components(color)
        func linear(_ value: CGFloat) -> Double {
            let channel = Double(value * rgb.alpha)
            return channel <= 0.04045 ? channel / 12.92 : pow((channel + 0.055) / 1.055, 2.4)
        }
        let luminance = 0.2126 * linear(rgb.red) + 0.7152 * linear(rgb.green) + 0.0722 * linear(rgb.blue)
        return (luminance + 0.05) / 0.05
    }

    private func components(_ color: Color) -> (red: CGFloat, green: CGFloat, blue: CGFloat, alpha: CGFloat) {
        var red: CGFloat = 0
        var green: CGFloat = 0
        var blue: CGFloat = 0
        var alpha: CGFloat = 0
        XCTAssertTrue(UIColor(color).getRed(&red, green: &green, blue: &blue, alpha: &alpha))
        return (red, green, blue, alpha)
    }
}
