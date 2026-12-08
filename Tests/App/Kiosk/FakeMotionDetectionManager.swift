#if !targetEnvironment(macCatalyst)
@testable import Shared

/// A motion detector with a camera, whose motion state the test sets, that never starts a capture
/// session: it only records who observes it.
final class FakeMotionDetectionManager: MotionDetectionManager {
    var motion = false
    private(set) var observerCount = 0

    override var canDetectMotion: Bool { true }
    override var isMotionDetected: Bool { motion }

    override func register(observer: MotionDetectionObserver) {
        observerCount += 1
    }

    override func unregister(observer: MotionDetectionObserver) {
        observerCount -= 1
    }
}
#endif
