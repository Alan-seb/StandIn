import CoreLocation

/// Coarse coordinates for local solar math and the weather forecast.
struct Coordinate: Equatable, Sendable {
    var latitude: Double
    var longitude: Double
}

/// One-shot location: no continuous updates, so no background battery cost.
@MainActor
protocol LocationServicing: AnyObject {
    var coordinate: Coordinate? { get }
    /// True only after the user refused; widgets then show "Enable location".
    var isDenied: Bool { get }
    var onChange: (() -> Void)? { get set }
    func requestOneShot(allowPrompt: Bool)
}

/// Asks for When-In-Use location once. A denial is silent: Night mode falls back
/// to a fixed window, so nothing crashes or blocks (hard constraint 4).
@MainActor
final class LocationService: NSObject, LocationServicing {
    private let manager = CLLocationManager()
    private var lastCoordinate: Coordinate?
    var coordinate: Coordinate? { isAuthorized ? lastCoordinate : nil }
    var onChange: (() -> Void)?
    private var isRequesting = false
    private var awaitingAuthorization = false

    private var isAuthorized: Bool {
        manager.authorizationStatus == .authorizedWhenInUse || manager.authorizationStatus == .authorizedAlways
    }

    var isDenied: Bool {
        switch manager.authorizationStatus {
        case .denied, .restricted: return true
        default: return false
        }
    }

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyKilometer
    }

    func requestOneShot(allowPrompt: Bool) {
        switch manager.authorizationStatus {
        case .notDetermined:
            if allowPrompt && !awaitingAuthorization {
                awaitingAuthorization = true
                manager.requestWhenInUseAuthorization()
            }
        case .authorizedWhenInUse, .authorizedAlways:
            guard coordinate == nil, !isRequesting else { return }
            isRequesting = true
            manager.requestLocation()
        default:
            break
        }
    }
}

extension LocationService: CLLocationManagerDelegate {
    nonisolated func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        MainActor.assumeIsolated {
            let shouldResolve = awaitingAuthorization && isAuthorized
            awaitingAuthorization = false
            if !isAuthorized {
                lastCoordinate = nil
                isRequesting = false
            }
            if shouldResolve { requestOneShot(allowPrompt: false) }
            onChange?()
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let raw = locations.last?.coordinate else { return }
        MainActor.assumeIsolated {
            isRequesting = false
            guard isAuthorized else { return }
            lastCoordinate = Coordinate(latitude: raw.latitude, longitude: raw.longitude)
            onChange?()
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        MainActor.assumeIsolated {
            isRequesting = false
            onChange?()
        }
    }
}
