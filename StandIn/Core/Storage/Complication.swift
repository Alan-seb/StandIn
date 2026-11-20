/// Optional extra readouts shown under a clock face (DESIGN §5, §11).
enum Complication: String, Codable, CaseIterable, Identifiable, Sendable {
    case date
    case weather
    case nextAlarm

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .date: return "Date"
        case .weather: return "Weather"
        case .nextAlarm: return "Next alarm"
        }
    }
}
