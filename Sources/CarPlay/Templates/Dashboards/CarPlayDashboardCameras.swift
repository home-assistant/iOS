#if !os(macOS)
import Combine
import Foundation
import Shared
import UIKit

/// The cameras on a server's dashboards: their stills, and the player they open.
@MainActor
final class CarPlayDashboardCameras {
    /// Sends the cameras that have a new still.
    let stillChanges = PassthroughSubject<Set<String>, Never>()

    private let stills: CarPlayCameraStillLoader
    private let player: CarPlayCameraPlayer
    private let videoSupport: () -> Bool
    private var playTask: Task<Void, Never>?

    init(
        stills: CarPlayCameraStillLoader = CarPlayCameraStillLoader(),
        player: CarPlayCameraPlayer = CarPlayCameraPlayer(),
        isVideoSupported: @escaping () -> Bool = { [videoSupport = CarPlayVideoSupport()] in videoSupport.isSupported }
    ) {
        self.videoSupport = isVideoSupported
        self.stills = stills
        self.player = player
        stills.onChange = { [stillChanges] in stillChanges.send($0) }
    }

    var isVideoSupported: Bool {
        videoSupport()
    }

    func still(for camera: CarPlayCamera) -> UIImage? {
        stills.still(for: camera)
    }

    func restoreStills(of cameras: [CarPlayCamera]) {
        stills.restoreMissing(cameras)
    }

    func refreshStills(of cameras: [CarPlayCamera]) {
        guard !cameras.isEmpty else { return }
        stills.refresh(cameras)
    }

    /// Plays a camera in CarPlay's video player.
    ///
    /// - Parameter completion: called once the player opened or failed to, for its card to stop loading.
    func play(
        _ camera: CarPlayCamera,
        onFailure: @escaping (CarPlayOperationError) -> Void,
        completion: @escaping () -> Void
    ) {
        guard isVideoSupported else {
            onFailure(.videoNotSupported)
            completion()
            return
        }
        playTask?.cancel()
        player.onFailure = onFailure
        let artwork = still(for: camera)
        playTask = Task { [player] in
            defer { completion() }
            do {
                try await player.play(camera, artwork: artwork)
            } catch let error as CarPlayOperationError where !Task.isCancelled {
                onFailure(error)
            } catch {
                // Another camera was selected while this one was loading.
            }
        }
    }

    func stopPlayback() {
        playTask?.cancel()
        player.stop()
    }
}
#endif
