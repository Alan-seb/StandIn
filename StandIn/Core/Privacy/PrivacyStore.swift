import Observation

@MainActor
@Observable
final class PrivacyStore {
    private let services: PrivacyServices
    private var motionActive = false
    private var lockGeneration = 0

    private(set) var isUnlocked = false
    private(set) var isAuthenticating = false
    private(set) var authenticationFailed = false
    private(set) var motionFailed = false

    var canAuthenticate: Bool { services.authentication.isAvailable }
    var motionIsAvailable: Bool { services.motion.isAvailable && !motionFailed }

    init(services: PrivacyServices) {
        self.services = services
    }

    func unlock() async -> Bool {
        guard !isAuthenticating else { return false }
        isAuthenticating = true
        authenticationFailed = false
        let generation = lockGeneration
        defer { isAuthenticating = false }

        let authenticated = await services.authentication.authenticate()
        guard generation == lockGeneration else { return false }
        isUnlocked = authenticated
        authenticationFailed = !authenticated
        return authenticated
    }

    func lock() {
        lockGeneration += 1
        isUnlocked = false
        authenticationFailed = false
    }

    func setMotionEnabled(_ enabled: Bool, wake: @escaping () -> Void) {
        let active = enabled && motionIsAvailable
        guard motionActive != active else { return }
        motionActive = active
        if active {
            services.motion.start(onWake: wake, onFailure: { [weak self] in
                self?.motionFailed = true
                self?.motionActive = false
            })
        } else {
            services.motion.stop()
        }
    }

    func retryMotion() { motionFailed = false }
}
