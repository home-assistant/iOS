#if !os(macOS)
import Foundation
import HAKit
import Shared
import UIKit

/// Loads the stills CarPlay shows on the cards of cameras, and keeps the last one of each.
final class CarPlayCameraStillLoader {
    /// Shortest time between two stills of the same camera. Each one makes the camera produce an
    /// image, travels over the phone's mobile data and redraws a row the driver may be tapping.
    private static let interval: TimeInterval = 5 * 60
    private static let timeout: TimeInterval = 8
    /// Stills are requested in the order of the cards. A few at a time, so a camera that doesn't answer
    /// doesn't hold back the ones after it.
    private static let simultaneousRequests = 3
    /// First stills arriving within this time are drawn together.
    private static let redrawDelay: TimeInterval = 0.3
    /// The same for those that take the place of one already shown. A new still makes CarPlay receive
    /// every image of its row again, and taps wait meanwhile, so rows are redrawn as seldom as possible.
    private static let replacementDelay: TimeInterval = 3

    typealias Load = (HomeAssistantAPI, String) async throws -> UIImage

    /// Called with the cameras that have a new still.
    var onChange: ((Set<String>) -> Void)?

    private let cache: CarPlayCameraStillCache
    private let load: Load
    private var stills: [String: UIImage] = [:]
    private var dates: [String: Date] = [:]
    private var pending: [CarPlayCamera] = []
    private var tasks: [Task<Void, Never>] = []
    private var changedEntityIds: Set<String> = []

    init(
        cache: CarPlayCameraStillCache = CarPlayCameraStillCache(),
        load: @escaping Load = { try await $0.getCameraSnapshot(cameraEntityID: $1).asyncValue(timeout: timeout) }
    ) {
        self.cache = cache
        self.load = load
        cache.removeStills(exceptForServers: Current.servers.all.map(\.identifier.rawValue))
    }

    deinit {
        tasks.forEach { $0.cancel() }
    }

    func still(for camera: CarPlayCamera) -> UIImage? {
        stills[camera.entityId]
    }

    /// Starts from the stills kept on the phone, forgetting those of another server.
    func restore(_ cameras: [CarPlayCamera]) {
        stills = cache.stills(for: cameras)
        dates = [:]
    }

    /// Adds the stills kept on the phone of cameras that have none yet.
    func restoreMissing(_ cameras: [CarPlayCamera]) {
        let missing = cameras.filter { stills[$0.entityId] == nil && dates[$0.entityId] == nil }
        stills.merge(cache.stills(for: missing)) { current, _ in current }
    }

    func cancel() {
        tasks.forEach { $0.cancel() }
        tasks = []
    }

    /// Loads the missing and outdated stills, first cards first, and tells about each as soon as it's in.
    func refresh(_ cameras: [CarPlayCamera]) {
        // The cards showing them need iOS 26.4.
        guard #available(iOS 26.4, macOS 26.4, *) else { return }
        cancel()

        let now = Current.date()
        pending = cameras.filter { camera in
            guard camera.isAvailable else { return false }
            guard let date = dates[camera.entityId] else { return true }
            return now.timeIntervalSince(date) >= Self.interval
        }
        guard let serverId = pending.first?.serverId,
              let server = Current.servers.server(forServerIdentifier: serverId),
              let api = Current.api(for: server) else { return }
        tasks = (0 ..< Self.simultaneousRequests).map { _ in
            Task { @MainActor [weak self, load] in
                while !Task.isCancelled, let camera = self?.nextPending() {
                    var image: UIImage?
                    do {
                        image = try await CarPlayCameraStillCache.scaledDown(load(api, camera.entityId))
                    } catch {
                        Current.Log.error("CarPlay failed to load a still of \(camera.entityId): \(error)")
                    }
                    guard !Task.isCancelled else { return }
                    self?.finish(image, for: camera)
                }
            }
        }
    }

    private func nextPending() -> CarPlayCamera? {
        pending.isEmpty ? nil : pending.removeFirst()
    }

    private func finish(_ image: UIImage?, for camera: CarPlayCamera) {
        dates[camera.entityId] = Current.date()
        guard let image else { return }
        let isReplacement = stills[camera.entityId] != nil
        stills[camera.entityId] = image
        cache.store(image, for: camera)

        let isRedrawScheduled = !changedEntityIds.isEmpty
        changedEntityIds.insert(camera.entityId)
        guard !isRedrawScheduled else { return }
        let delay = isReplacement ? Self.replacementDelay : Self.redrawDelay
        DispatchQueue.main.asyncAfter(deadline: .now() + delay) { [weak self] in
            guard let self else { return }
            let entityIds = changedEntityIds
            changedEntityIds = []
            onChange?(entityIds)
        }
    }
}
#endif
