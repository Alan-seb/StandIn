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
