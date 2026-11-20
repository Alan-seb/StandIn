/// Clock face kinds (DESIGN §5). Multiple saved versions of one kind are allowed (D9).
enum FaceKind: String, Codable, CaseIterable, Identifiable, Sendable {
    case digital
    case analog
    case world
    case solar
    case float

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .digital: return "Digital"
        case .analog: return "Analog"
        case .world: return "World"
        case .solar: return "Solar"
        case .float: return "Float"
        }
    }
}
