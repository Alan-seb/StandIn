import CoreMotion
import LocalAuthentication

@MainActor
protocol MotionWakeServicing: AnyObject {
    var isAvailable: Bool { get }
    func start(onWake: @escaping () -> Void, onFailure: @escaping () -> Void)
    func stop()
}

@MainActor
protocol DeviceAuthenticating: AnyObject {
    var isAvailable: Bool { get }
    func authenticate() async -> Bool
}

struct PrivacyServices {
    let motion: MotionWakeServicing
    let authentication: DeviceAuthenticating

    @MainActor
    static func live() -> Self {
        PrivacyServices(motion: MotionWakeService(), authentication: DeviceAuthenticationService())
    }

    #if DEBUG
    @MainActor
    static func preview() -> Self {
        PrivacyServices(motion: PreviewMotion(), authentication: PreviewAuthentication())
    }
    #endif
}

@MainActor
private final class DeviceAuthenticationService: DeviceAuthenticating {
    var isAvailable: Bool { LAContext().canEvaluatePolicy(.deviceOwnerAuthentication, error: nil) }

    func authenticate() async -> Bool {
        let context = LAContext()
        guard context.canEvaluatePolicy(.deviceOwnerAuthentication, error: nil) else { return false }
        return (try? await context.evaluatePolicy(
            .deviceOwnerAuthentication, localizedReason: "Unlock private content in StandIn."
        )) == true
    }
}

@MainActor
private final class MotionWakeService: MotionWakeServicing {
    private let manager = CMMotionManager()
    private var detector = MotionWakeDetector()
    private var generation = 0
    var isAvailable: Bool { manager.isAccelerometerAvailable }

    func start(onWake: @escaping () -> Void, onFailure: @escaping () -> Void) {
        guard manager.isAccelerometerAvailable, !manager.isAccelerometerActive else { return }
        generation += 1
        let generation = self.generation
        detector = MotionWakeDetector()
        manager.accelerometerUpdateInterval = 0.2
        manager.startAccelerometerUpdates(to: .main) { [weak self] sample, error in
            MainActor.assumeIsolated {
                guard let self, self.generation == generation else { return }
                if error != nil {
                    self.stop()
                    onFailure()
                } else if let acceleration = sample?.acceleration,
                          self.detector.register(x: acceleration.x, y: acceleration.y, z: acceleration.z) {
                    onWake()
                }
            }
        }
    }

    func stop() {
        generation += 1
        manager.stopAccelerometerUpdates()
    }
}

#if DEBUG
@MainActor
private final class PreviewMotion: MotionWakeServicing {
    let isAvailable = false
    func start(onWake: @escaping () -> Void, onFailure: @escaping () -> Void) {}
    func stop() {}
}

@MainActor
private final class PreviewAuthentication: DeviceAuthenticating {
    let isAvailable = true
    func authenticate() async -> Bool { true }
}
#endif
