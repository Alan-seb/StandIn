import Foundation

enum WorldCity: String, Codable, CaseIterable, Identifiable, Sendable {
    case bengaluru, london, newYork, losAngeles, paris, dubai, singapore, tokyo, sydney, hoChiMinhCity, sanFrancisco

    static let defaults: [Self] = [.bengaluru, .london, .newYork]
    static let limit = 4

    var id: Self { self }

    var name: String {
        switch self {
        case .bengaluru: return "Bengaluru"
        case .london: return "London"
        case .newYork: return "New York"
        case .losAngeles: return "Los Angeles"
        case .paris: return "Paris"
        case .dubai: return "Dubai"
        case .singapore: return "Singapore"
        case .tokyo: return "Tokyo"
        case .sydney: return "Sydney"
        case .hoChiMinhCity: return "Ho Chi Minh City"
        case .sanFrancisco: return "San Francisco"
        }
    }

    private var region: (zone: String, latitude: Double, longitude: Double) {
        switch self {
        case .bengaluru: return ("Asia/Kolkata", 12.97, 77.59)
        case .london: return ("Europe/London", 51.51, -0.13)
        case .newYork: return ("America/New_York", 40.71, -74.01)
        case .losAngeles: return ("America/Los_Angeles", 34.05, -118.24)
        case .paris: return ("Europe/Paris", 48.86, 2.35)
        case .dubai: return ("Asia/Dubai", 25.20, 55.27)
        case .singapore: return ("Asia/Singapore", 1.35, 103.82)
        case .tokyo: return ("Asia/Tokyo", 35.68, 139.69)
        case .sydney: return ("Australia/Sydney", -33.87, 151.21)
        case .hoChiMinhCity: return ("Asia/Ho_Chi_Minh", 10.82, 106.63)
        case .sanFrancisco: return ("America/Los_Angeles", 37.77, -122.42)
        }
    }

    var timeZone: TimeZone { TimeZone(identifier: region.zone) ?? .gmt }

    func isDaylight(at date: Date) -> Bool {
        let day = SolarCalculator.solarDay(
            for: date, latitude: region.latitude, longitude: region.longitude, timeZone: timeZone
        )
        guard let sunrise = day.sunrise, let sunset = day.sunset else { return false }
        return date >= sunrise && date < sunset
    }

    func offset(at date: Date, comparedTo local: TimeZone = .current) -> Double {
        Double(timeZone.secondsFromGMT(for: date) - local.secondsFromGMT(for: date)) / 3600
    }
}
