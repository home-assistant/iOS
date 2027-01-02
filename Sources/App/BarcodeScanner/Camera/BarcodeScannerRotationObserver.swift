import AVFoundation
#if os(macOS)
import AppKit
#else
import UIKit
#endif

/// Follows how far the camera's picture has to be turned to be upright on the screen.
///
/// The angle is the system's to say: it depends on how the camera is mounted, and on an iPhone Duo on
/// which of the two displays the app is on, neither of which the interface orientation tells.
@available(iOS 17, macOS 14, *)
@MainActor
final class BarcodeScannerRotationObserver {
    typealias Coordinator = AVCaptureDevice.RotationCoordinator

    private let source: NSObject
    private var observation: NSKeyValueObservation?

    /// - Parameter apply: Called with the angle now, and each time it changes.
    init<Source: NSObject>(
        source: Source,
        angle: KeyPath<Source, CGFloat>,
        apply: @escaping @MainActor (CGFloat) -> Void
    ) {
        self.source = source
        // An observation only tells of changes, not of the angle there is to begin with.
        apply(source[keyPath: angle])
        self.observation = source.observe(angle) { source, _ in
            // The system reports on the main queue.
            MainActor.assumeIsolated { apply(source[keyPath: angle]) }
        }
    }

    /// - Parameter layer: The layer the picture is shown in. It has to be in a window: where it is on the
    ///   screen is part of the answer.
    /// - Returns: `nil` without a camera.
    static func following(
        _ camera: AVCaptureDevice?,
        shownIn layer: CALayer,
        apply: @escaping @MainActor (CGFloat) -> Void
    ) -> BarcodeScannerRotationObserver? {
        let angle = \Coordinator.videoRotationAngleForHorizonLevelPreview
        return camera.map { .init(source: Coordinator(device: $0, previewLayer: layer), angle: angle, apply: apply) }
    }
}
