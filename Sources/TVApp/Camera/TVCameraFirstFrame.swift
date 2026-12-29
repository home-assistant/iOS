import Foundation
import LiveKitWebRTC

/// Tells when a camera's stream has its first picture. It draws nothing.
final class TVCameraFirstFrame: NSObject, LKRTCVideoRenderer {
    private let lock = NSLock()
    private var onStart: (() -> Void)?

    init(onStart: @escaping () -> Void) {
        self.onStart = onStart
    }

    func setSize(_ size: CGSize) {}

    func renderFrame(_ frame: LKRTCVideoFrame?) {
        guard frame != nil else {
            return
        }
        // Frames come on a thread of WebRTC's.
        let onStart = lock.withLock {
            defer { self.onStart = nil }
            return self.onStart
        }
        onStart?()
    }
}
