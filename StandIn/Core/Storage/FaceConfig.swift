import Foundation

/// One saved clock design (ARCHITECTURE §5). Multiple versions of the same
/// `kind` are allowed (D9) — e.g. "Digital – orange – seconds".
struct FaceConfig: Codable, Identifiable, Equatable, Sendable {
    var id: UUID
    var kind: FaceKind
    var name: String
    var color: ColorToken
    var showSeconds: Bool
    var showDate: Bool
    /// `nil` follows the system 12/24-hour setting.
    var use24Hour: Bool?
    var complications: [Complication]
    var worldCities: [WorldCity]?
    var analogNumerals: Bool?
    var analogDateWindow: Bool?
    var showsNextAlarm: Bool?
    var floatSpeed: Double?

    var cities: [WorldCity] {
        var seen = Set<WorldCity>()
        let selected = (worldCities ?? WorldCity.defaults).filter { seen.insert($0).inserted }
        return selected.isEmpty ? WorldCity.defaults : Array(selected.prefix(WorldCity.limit))
    }

    var displaysNextAlarm: Bool { showsNextAlarm ?? true }
    var displaysAnalogDateWindow: Bool { analogDateWindow ?? (showDate && !complications.contains(.date)) }

    var driftSpeed: Double { min(2, max(0.5, floatSpeed ?? 1)) }

    func duplicated() -> FaceConfig {
        var copy = self
        copy.id = UUID()
        copy.name += " copy"
        return copy
    }

    init(
        id: UUID = UUID(),
        kind: FaceKind,
        name: String? = nil,
        color: ColorToken = .white,
        showSeconds: Bool = false,
        showDate: Bool = true,
        use24Hour: Bool? = nil,
        complications: [Complication] = []
    ) {
        self.id = id
        self.kind = kind
        self.name = name ?? kind.displayName
        self.color = color
        self.showSeconds = showSeconds
        self.showDate = showDate
        self.use24Hour = use24Hour
        self.complications = complications
    }
}
