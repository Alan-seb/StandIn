import Foundation
import OSLog

/// Network seam for the Weather widget. `Sendable` so the store can await a
/// fetch without hopping off the main actor for the response model.
protocol WeatherServicing: Sendable {
    func fetch(latitude: Double, longitude: Double, now: Date) async throws -> WeatherSnapshot
}

/// Open-Meteo current conditions + today's high/low + next hours (no API key).
struct WeatherService: WeatherServicing {
    enum Failure: LocalizedError {
        case badResponse
        case incompleteData

        var errorDescription: String? {
            switch self {
            case .badResponse: return "Weather service returned an invalid response."
            case .incompleteData: return "Weather service returned incomplete data."
            }
        }
    }

    private static let logger = Logger(subsystem: "com.alox.standin", category: "Weather")

    private let session: URLSession
    private let usesFahrenheit: Bool

    init(session: URLSession = .shared, usesFahrenheit: Bool = WeatherService.localeUsesFahrenheit()) {
        self.session = session
        self.usesFahrenheit = usesFahrenheit
    }

    func fetch(latitude: Double, longitude: Double, now: Date) async throws -> WeatherSnapshot {
        var components = URLComponents(string: "https://api.open-meteo.com/v1/forecast")
        components?.queryItems = [
            URLQueryItem(name: "latitude", value: String(format: "%.2f", latitude)),
            URLQueryItem(name: "longitude", value: String(format: "%.2f", longitude)),
            URLQueryItem(name: "current", value: "temperature_2m,weather_code,is_day"),
            URLQueryItem(name: "daily", value: "temperature_2m_max,temperature_2m_min,weather_code"),
            URLQueryItem(name: "hourly", value: "temperature_2m"),
            URLQueryItem(name: "forecast_days", value: "4"),
            URLQueryItem(name: "timezone", value: "auto"),
            URLQueryItem(name: "temperature_unit", value: usesFahrenheit ? "fahrenheit" : "celsius")
        ]
        guard let url = components?.url else { throw Failure.badResponse }

        let (data, response) = try await session.data(from: url)
        guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else {
            throw Failure.badResponse
        }
        return try Self.decode(data, now: now, unitSymbol: usesFahrenheit ? "°F" : "°C")
    }

    /// Internal for decoding tests: no network, deterministic `fetchedAt`.
    static func decode(_ data: Data, now: Date, unitSymbol: String) throws -> WeatherSnapshot {
        let payload: Payload
        do {
            payload = try JSONDecoder().decode(Payload.self, from: data)
        } catch {
            logger.error("Weather decode failed: \(error.localizedDescription, privacy: .public)")
            throw error
        }
        guard let high = payload.daily.high.first ?? nil,
              let low = payload.daily.low.first ?? nil else {
            throw Failure.incompleteData
        }

        let hourKey = String(payload.current.time.prefix(13))
        let hours = payload.hourly.time.firstIndex { $0.hasPrefix(hourKey) }.map { index in
            payload.hourly.temperature.dropFirst(index + 1).prefix(6).enumerated().compactMap { offset, value in
                value.map { (offset: offset + 1, value: $0) }
            }
        } ?? []
        let daily = (payload.daily.time ?? []).prefix(4).enumerated().compactMap { index, day -> WeatherSnapshot.ForecastDay? in
            guard payload.daily.high.indices.contains(index), payload.daily.low.indices.contains(index),
                  let high = payload.daily.high[index], let low = payload.daily.low[index] else { return nil }
            let codes = payload.daily.code ?? []
            return WeatherSnapshot.ForecastDay(localDate: day, high: high, low: low,
                                               weatherCode: codes.indices.contains(index) ? codes[index] : nil)
        }

        return WeatherSnapshot(
            temperature: payload.current.temperature,
            high: high,
            low: low,
            weatherCode: payload.current.code,
            isDay: payload.current.isDay == 1,
            hourly: hours.map(\.value),
            unitSymbol: unitSymbol,
            fetchedAt: now,
            daily: daily,
            hourOffsets: hours.map(\.offset)
        )
    }

    static func localeUsesFahrenheit(_ locale: Locale = .current) -> Bool {
        locale.measurementSystem == .us
    }

    // MARK: - Wire format

    private struct Payload: Decodable {
        struct Current: Decodable {
            let time: String
            let temperature: Double
            let code: Int
            let isDay: Int

            enum CodingKeys: String, CodingKey {
                case time
                case temperature = "temperature_2m"
                case code = "weather_code"
                case isDay = "is_day"
            }
        }

        struct Daily: Decodable {
            let high: [Double?]
            let low: [Double?]
            let time: [String]?
            let code: [Int?]?

            enum CodingKeys: String, CodingKey {
                case high = "temperature_2m_max"
                case low = "temperature_2m_min"
                case time
                case code = "weather_code"
            }
        }

        struct Hourly: Decodable {
            let time: [String]
            let temperature: [Double?]

            enum CodingKeys: String, CodingKey {
                case time
                case temperature = "temperature_2m"
            }
        }

        let current: Current
        let daily: Daily
        let hourly: Hourly
    }
}

// MARK: - Cache

/// Small JSON cache so the widget still shows the last reading offline.
protocol WeatherCaching {
    func load() -> WeatherSnapshot?
    func save(_ snapshot: WeatherSnapshot)
}

final class FileWeatherCache: WeatherCaching {
    private static let fileName = "weather-cache.json"

    private let fileURL: URL

    init(fileManager: FileManager = .default) {
        let base = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? fileManager.temporaryDirectory
        fileURL = base
            .appendingPathComponent("StandIn", isDirectory: true)
            .appendingPathComponent(Self.fileName, conformingTo: .json)
    }

    func load() -> WeatherSnapshot? {
        guard let data = try? Data(contentsOf: fileURL) else { return nil }
        return try? JSONDecoder().decode(WeatherSnapshot.self, from: data)
    }

    func save(_ snapshot: WeatherSnapshot) {
        do {
            try FileManager.default.createDirectory(
                at: fileURL.deletingLastPathComponent(),
                withIntermediateDirectories: true
            )
            let data = try JSONEncoder().encode(snapshot)
            try data.write(to: fileURL, options: .atomic)
        } catch {
            // A missing cache only means "no offline reading"; never fatal.
        }
    }
}
