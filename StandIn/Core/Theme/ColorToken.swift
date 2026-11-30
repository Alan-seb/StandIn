import SwiftUI

/// Persisted accent choice (DESIGN §7).
///
/// Stored in `FaceConfig` / `StackConfig`, so it stays `Codable` and free of
/// SwiftUI types. Use `color` only in views, through `Theme`.
enum ColorToken: String, Codable, CaseIterable, Identifiable, Sendable {
    case white
    case orange
    case green
    case cyan
    case pink
    case purple

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .white: return "White"
        case .orange: return "Orange"
        case .green: return "Green"
        case .cyan: return "Cyan"
        case .pink: return "Pink"
        case .purple: return "Purple"
        }
    }

    /// Text and controls use lighter variants where the swatch is below 7:1 on black.
    var readableColor: Color {
        switch self {
        case .pink: return Theme.Palette.readablePink
        case .purple: return Theme.Palette.readablePurple
        default: return color
        }
    }

    /// Normal-mode color. Night mode overrides this with red (see `Theme.color(for:)`).
    var color: Color {
        switch self {
        case .white: return Theme.Palette.white
        case .orange: return Theme.Palette.orange
        case .green: return Theme.Palette.green
        case .cyan: return Theme.Palette.cyan
        case .pink: return Theme.Palette.pink
        case .purple: return Theme.Palette.purple
        }
    }
}
