import Foundation

/// Sunrise and sunset for one local day (D4: computed offline, no network).
struct SolarDay: Equatable, Sendable {
    var sunrise: Date?
    var sunset: Date?

    var isPolarDay: Bool { sunrise == nil && sunset == nil }
}

/// Offline NOAA sunrise/sunset math (ARCHITECTURE §4).
///
/// Accurate to a minute or two for most latitudes, which is all Night mode
/// needs. No location permission is required to call this: the caller passes
/// the coordinates it already has. Polar days/nights yield `nil` times.
enum SolarCalculator {
    /// Zenith for the sun's upper limb at official sunrise/sunset.
    private static let zenithDegrees = 90.833

    static func solarDay(
        for date: Date,
        latitude: Double,
        longitude: Double,
        timeZone: TimeZone = .current
    ) -> SolarDay {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone

        guard let dayOfYear = calendar.ordinality(of: .day, in: .year, for: date) else {
            return SolarDay()
        }

        return SolarDay(
            sunrise: event(
                dayOfYear: dayOfYear,
                for: date,
                latitude: latitude,
                longitude: longitude,
                timeZone: timeZone,
                rising: true
            ),
            sunset: event(
                dayOfYear: dayOfYear,
                for: date,
                latitude: latitude,
                longitude: longitude,
                timeZone: timeZone,
                rising: false
            )
        )
    }

    // MARK: - NOAA algorithm

    private static func event(
        dayOfYear: Int,
        for date: Date,
        latitude: Double,
        longitude: Double,
        timeZone: TimeZone,
        rising: Bool
    ) -> Date? {
        let longitudeHour = longitude / 15
        let approximateTime = Double(dayOfYear) + ((rising ? 6 : 18) - longitudeHour) / 24

        let meanAnomaly = 0.9856 * approximateTime - 3.289
        let meanAnomalyRad = radians(meanAnomaly)

        var trueLongitude = meanAnomaly
            + 1.916 * sin(meanAnomalyRad)
            + 0.020 * sin(2 * meanAnomalyRad)
            + 282.634
        trueLongitude = normalizedDegrees(trueLongitude)
        let trueLongitudeRad = radians(trueLongitude)

        var rightAscension = degrees(atan(0.91764 * tan(trueLongitudeRad)))
        rightAscension = normalizedDegrees(rightAscension)
        // NOAA: keep right ascension in the same quadrant as true longitude.
        let longitudeQuadrant = floor(trueLongitude / 90) * 90
        let rightAscensionQuadrant = floor(rightAscension / 90) * 90
        rightAscension += longitudeQuadrant - rightAscensionQuadrant
        rightAscension /= 15

        let sinDeclination = 0.39782 * sin(trueLongitudeRad)
        let cosDeclination = cos(asin(sinDeclination))
        let latitudeRad = radians(latitude)

        let cosHourAngle = (cos(radians(zenithDegrees)) - sinDeclination * sin(latitudeRad))
            / (cosDeclination * cos(latitudeRad))

        // Polar day (sun never crosses the horizon) or polar night.
        guard cosHourAngle > -1, cosHourAngle < 1 else { return nil }

        var hourAngle = degrees(acos(cosHourAngle))
        if rising {
            hourAngle = 360 - hourAngle
        }
        hourAngle /= 15

        let localMeanTime = hourAngle + rightAscension - 0.06571 * approximateTime - 6.622
        let universalTime = normalizedHours(localMeanTime - longitudeHour)

        // Build the instant from the *local* calendar day at that location.
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        let components = calendar.dateComponents([.year, .month, .day], from: date)
        var utcCalendar = Calendar(identifier: .gregorian)
        utcCalendar.timeZone = TimeZone(secondsFromGMT: 0) ?? timeZone
        guard let midnightUTC = utcCalendar.date(from: components) else { return nil }

        let candidate = midnightUTC.addingTimeInterval(universalTime * 3600)
        return pinnedToLocalDay(candidate, localDate: date, calendar: calendar)
    }

    /// Far-east/west longitudes can push the UT event onto the neighbouring UTC
    /// day. The event belongs to the location's local calendar day, so shift it
    /// there before returning (Sydney sunrise is 21:00 UTC the day before).
    private static func pinnedToLocalDay(_ candidate: Date, localDate: Date, calendar: Calendar) -> Date {
        for shift in [-1, 0, 1] {
            let shifted = candidate.addingTimeInterval(Double(shift) * 86_400)
            if calendar.isDate(shifted, inSameDayAs: localDate) {
                return shifted
            }
        }
        return candidate
    }

    // MARK: - Helpers

    private static func radians(_ degrees: Double) -> Double {
        degrees * .pi / 180
    }

    private static func degrees(_ radians: Double) -> Double {
        radians * 180 / .pi
    }

    private static func normalizedDegrees(_ value: Double) -> Double {
        let remainder = value.truncatingRemainder(dividingBy: 360)
        return remainder >= 0 ? remainder : remainder + 360
    }

    private static func normalizedHours(_ value: Double) -> Double {
        let remainder = value.truncatingRemainder(dividingBy: 24)
        return remainder >= 0 ? remainder : remainder + 24
    }
}
