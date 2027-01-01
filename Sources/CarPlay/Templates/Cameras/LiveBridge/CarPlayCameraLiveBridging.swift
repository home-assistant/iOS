#if !os(macOS)
import Foundation

/// A source of live video for one camera that `AVPlayer` can open from an address on the phone.
protocol CarPlayCameraLiveBridging: AnyObject {
    /// Called on the main queue when there is no video, or no more of it.
    var onFailure: ((Error) -> Void)? { get set }

    /// Returns the stream's address, which can be opened at once. The video follows as soon as the camera
    /// sends it, or `onFailure` is called.
    @MainActor
    func start() async throws -> URL
    /// Call on the main queue.
    func stop()
}
#endif
