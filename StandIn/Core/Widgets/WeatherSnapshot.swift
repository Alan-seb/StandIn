import Foundation

/// Normalized Open-Meteo response plus the time it was fetched (for the
/// "updated 3h ago" rule in DESIGN §13).
struct WeatherSnapshot: Codable, Equatable, Sendable {
    /// Weather older than this shows its age and is refreshed first (DESIGN §13).
    static let staleAfter: TimeInterval = 3 * 60 * 60

    var temperature: Double
    var high: Double
    var low: Double
    var weatherCode: Int
    var isDay: Bool
    var hourly: [Double]
    /// "°C" or "°F", used for display and VoiceOver.
    var unitSymbol: String
    var fetchedAt: Date
    /// Optional so forecasts cached by earlier releases remain readable.
    var daily: [ForecastDay]? = nil
    var hourOffsets: [Int]? = nil

    struct ForecastDay: Codable, Equatable, Sendable {
        let localDate: String
        let high: Double
        let low: Double
        let weatherCode: Int?

        var weekday: String {
            let fields = localDate.split(separator: "-").compactMap { Int($0) }
            guard fields.count == 3 else { return localDate }
            var calendar = Calendar(identifier: .gregorian)
            calendar.timeZone = .gmt
            guard let day = calendar.date(from: DateComponents(year: fields[0], month: fields[1], day: fields[2])) else {
                return localDate
            }
            var format = Date.FormatStyle.dateTime.weekday(.abbreviated)
            format.timeZone = .gmt
            return day.formatted(format)
        }
    }

    var condition: WeatherCondition {
        WeatherCondition(code: weatherCode)
    }

    func isStale(at date: Date) -> Bool {
        date.timeIntervalSince(fetchedAt) > Self.staleAfter
    }

    func isChanging(at date: Date) -> Bool {
        guard !isStale(at: date), let minimum = hourly.min(), let maximum = hourly.max() else { return false }
        return maximum - minimum >= (unitSymbol == "°F" ? 5.4 : 3)
    }

    static func degrees(_ value: Double) -> String {
        "\(Int(value.rounded()))°"
    }
}

/// Coarse WMO code mapping (Open-Meteo returns WMO weather codes).
enum WeatherCondition: String, Sendable {
    case clear
    case partlyCloudy
    case cloudy
    case fog
    case drizzle
    case rain
    case snow
    case thunderstorm

    init(code: Int) {
        switch code {
        case 0: self = .clear
        case 1, 2: self = .partlyCloudy
        case 3: self = .cloudy
        case 45, 48: self = .fog
        case 51, 53, 55, 56, 57: self = .drizzle
        case 61, 63, 65, 66, 67, 80, 81, 82: self = .rain
        case 71, 73, 75, 77, 85, 86: self = .snow
        case 95, 96, 99: self = .thunderstorm
        default: self = .cloudy
        }
    }

    func symbolName(isDay: Bool) -> String {
        switch self {
        case .clear: return isDay ? "sun.max.fill" : "moon.stars.fill"
        case .partlyCloudy: return isDay ? "cloud.sun.fill" : "cloud.moon.fill"
        case .cloudy: return "cloud.fill"
        case .fog: return "cloud.fog.fill"
        case .drizzle: return "cloud.drizzle.fill"
        case .rain: return "cloud.rain.fill"
        case .snow: return "cloud.snow.fill"
        case .thunderstorm: return "cloud.bolt.rain.fill"
        }
    }

    var label: String {
        switch self {
        case .clear: return "Clear"
        case .partlyCloudy: return "Partly cloudy"
        case .cloudy: return "Cloudy"
        case .fog: return "Fog"
        case .drizzle: return "Drizzle"
        case .rain: return "Rain"
        case .snow: return "Snow"
        case .thunderstorm: return "Thunderstorm"
        }
    }
}
