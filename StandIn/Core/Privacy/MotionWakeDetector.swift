import Foundation

struct MotionWakeDetector {
    private var previous: (Double, Double, Double)?

    mutating func register(x: Double, y: Double, z: Double) -> Bool {
        let baseline = previous
        previous = (x, y, z)
        guard let (oldX, oldY, oldZ) = baseline else { return false }
        let change = hypot(hypot(x - oldX, y - oldY), z - oldZ)
        return change >= 0.32
    }
}
