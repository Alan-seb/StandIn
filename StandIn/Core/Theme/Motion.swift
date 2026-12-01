import Foundation

/// Animation durations from DESIGN §8/§13. Views use these instead of literals.
enum Motion {
    /// Smart Stack widget change: crossfade when motion is enabled (DESIGN §13).
    static let widgetCrossfade: Double = 0.4
    static let chromeFade: Double = 0.5
    static let musicReveal: Double = 0.42
    static let photoCrossfade: Double = 1
}
