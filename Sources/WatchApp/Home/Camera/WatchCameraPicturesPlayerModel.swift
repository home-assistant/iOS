import Foundation
import Shared
import UIKit

/// Shows a camera as its pictures, one after the other: the last method that can still show
/// something, and the one a camera without a stream starts with.
///
/// It stands where the MJPEG proxy stands on the phone, and shows the same pictures. The proxy sends
/// them at the camera's full size, which a watch cannot keep up with, so the watch asks for each one
/// itself at the size it draws it; see `WatchCameraStream`.
@MainActor
final class WatchCameraPicturesPlayerModel: ObservableObject {
    @Published private(set) var image: UIImage?
    /// Set when the pictures stopped coming. There is no method left to fall back to, so this one is
    /// shown.
    @Published private(set) var error: Error?
    /// The size the pictures are asked for at, in pixels, which the view sets from how it draws them.
    var size: CGSize = .zero

    var isLoading: Bool {
        image == nil && error == nil
    }

    private let server: Server
    private let cameraEntityId: String
    private var polling: Task<Void, Never>?
    /// How many requests in a row failed.
    private var failures = 0

    init(server: Server, cameraEntityId: String) {
        self.server = server
        self.cameraEntityId = cameraEntityId
    }

    func start() {
        guard polling == nil else { return }
        error = nil
        failures = 0
        polling = Task { [weak self] in
            while !Task.isCancelled {
                let asked = Current.date()
                guard let self, await showNextPicture() else { return }
                let wait = WatchCameraStream.pictureInterval - Current.date().timeIntervalSince(asked)
                if wait > 0 {
                    try? await Task.sleep(nanoseconds: UInt64(wait * 1_000_000_000))
                }
            }
        }
    }

    func stop() {
        polling?.cancel()
        polling = nil
    }

    /// Asks for one picture and shows it. Returns whether to go on asking.
    private func showNextPicture() async -> Bool {
        do {
            let picture = try await WatchCameraStream.fetchPicture(
                cameraEntityId: cameraEntityId,
                server: server,
                size: size
            )
            guard !Task.isCancelled else { return false }
            image = picture
            failures = 0
        } catch {
            guard !Task.isCancelled else { return false }
            failures += 1
            guard failures < WatchCameraStream.failureLimit else {
                Current.Log.error("Watch pictures of \(cameraEntityId) stopped: \(error.localizedDescription)")
                polling = nil
                self.error = error
                return false
            }
        }
        return true
    }
}
