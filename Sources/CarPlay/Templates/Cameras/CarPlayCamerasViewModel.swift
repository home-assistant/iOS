import Foundation
import HAKit
import Shared
import UIKit

final class CarPlayCamerasViewModel {
    /// Shortest time between two stills of the same camera. Each one makes the camera produce an
    /// image, travels over the phone's mobile data and redraws a row the driver may be tapping.
    private static let snapshotInterval: TimeInterval = 5 * 60
    private static let snapshotTimeout: TimeInterval = 8
    /// Stills are requested in the order of the cards. A few at a time, so a camera that doesn't answer
    /// doesn't hold back the ones after it.
    private static let simultaneousSnapshots = 3
    /// Stills arriving within this time are drawn together.
    private static let redrawDelay: TimeInterval = 0.3

    weak var templateProvider: CarPlayCamerasTemplate?

    private let player: CarPlayCameraPlayer
    private let stillCache: CarPlayCameraStillCache
    private let loadSnapshot: (HomeAssistantAPI, String) async throws -> UIImage

    /// Every camera in the last states, before hidden ones are left out.
    private var knownCameras: [CarPlayCamera]?
    private var cameras: [CarPlayCamera] = []
    private var snapshots: [String: UIImage] = [:]
    private var snapshotDates: [String: Date] = [:]
    private var pendingSnapshots: [CarPlayCamera] = []
    private var snapshotTasks: [Task<Void, Never>] = []
    private var entityIdsToRedraw: Set<String> = []
    private var playTask: Task<Void, Never>?

    init(
        player: CarPlayCameraPlayer = CarPlayCameraPlayer(),
        stillCache: CarPlayCameraStillCache = CarPlayCameraStillCache(),
        loadSnapshot: @escaping (HomeAssistantAPI, String) async throws -> UIImage = {
            try await $0.getCameraSnapshot(cameraEntityID: $1).asyncValue(timeout: snapshotTimeout)
        }
    ) {
        self.player = player
        self.stillCache = stillCache
        self.loadSnapshot = loadSnapshot
        stillCache.removeStills(exceptForServers: Current.servers.all.map(\.identifier.rawValue))
        player.onFailure = { [weak self] in self?.templateProvider?.presentOperationFailure($0) }
    }

    deinit {
        snapshotTasks.forEach { $0.cancel() }
        playTask?.cancel()
    }

    func update(serverId: String, entities: HACachedStates) {
        let updatedCameras = entities.all
            .filter { $0.domain == Domain.camera.rawValue }
            .map { entity in
                CarPlayCamera(
                    serverId: serverId,
                    entityId: entity.entityId,
                    name: entity.attributes.friendlyName ?? entity.entityId,
                    isAvailable: entity.state != Domain.State.unavailable.rawValue
                )
            }
            .sorted { ($0.name, $0.entityId) < ($1.name, $1.entityId) }

        // States arrive for every change of any entity; only rebuild the cards when a camera changed.
        guard updatedCameras != knownCameras else { return }
        if knownCameras?.first?.serverId != serverId {
            snapshots = stillCache.stills(for: updatedCameras)
            snapshotDates = [:]
        }
        knownCameras = updatedCameras
        cameras = arranged(updatedCameras, serverId: serverId)
        templateProvider?.show(cameras: cameras)
        refreshSnapshots()
    }

    /// Lets go of the cameras of another server, as this one may never answer.
    func selectServer(id: String) {
        guard let serverId = knownCameras?.first?.serverId, serverId != id else { return }
        stopPlayback()
        snapshotTasks.forEach { $0.cancel() }
        snapshotTasks = []
        knownCameras = nil
        cameras = []
        templateProvider?.showLoading()
    }

    /// The list is on screen again: picks up areas and hidden entities changed since it was built.
    func listWillAppear() {
        // The list can't be on screen while CarPlay's video player covers it, and a camera still starting
        // would open over whatever the driver went on to.
        stopPlayback()
        if let knownCameras, let serverId = knownCameras.first?.serverId {
            let arrangedCameras = arranged(knownCameras, serverId: serverId)
            if arrangedCameras != cameras {
                cameras = arrangedCameras
                templateProvider?.show(cameras: cameras)
            }
        }
        refreshSnapshots()
    }

    func snapshot(for camera: CarPlayCamera) -> UIImage? {
        snapshots[camera.entityId]
    }

    func play(_ camera: CarPlayCamera, completion: @escaping () -> Void) {
        playTask?.cancel()
        let snapshot = snapshot(for: camera)
        playTask = Task { @MainActor [weak self, player] in
            defer { completion() }
            do {
                try await player.play(camera, artwork: snapshot)
            } catch let error as CarPlayOperationError where !Task.isCancelled {
                self?.templateProvider?.presentOperationFailure(error)
            } catch {
                // Another camera was selected while this one was loading.
            }
        }
    }

    func stopPlayback() {
        playTask?.cancel()
        player.stop()
    }

    // MARK: - Order

    /// The visible cameras, those of an area together, in the order Home Assistant lists the areas.
    /// Cameras without an area come last.
    private func arranged(_ cameras: [CarPlayCamera], serverId: String) -> [CarPlayCamera] {
        let excludedEntityIds = excludedEntityIds(serverId: serverId)
        var remaining = cameras.filter { !excludedEntityIds.contains($0.entityId) }
        var arranged: [CarPlayCamera] = []
        for area in areas(serverId: serverId) {
            arranged += remaining.filter { area.entities.contains($0.entityId) }.map { camera in
                var camera = camera
                camera.areaName = area.name
                return camera
            }
            remaining.removeAll { area.entities.contains($0.entityId) }
        }
        return arranged + remaining
    }

    private func areas(serverId: String) -> [AppArea] {
        do {
            return try AppArea.fetchAreas(for: serverId)
        } catch {
            Current.Log.error("Failed to fetch areas for CarPlay cameras: \(error.localizedDescription)")
            return []
        }
    }

    private func excludedEntityIds(serverId: String) -> Set<String> {
        do {
            return try Set(
                EntityRegistryListForDisplay.Entity.config(serverId: serverId)
                    .filter { $0.entityCategory != nil || $0.isHidden }
                    .map(\.entityId)
            )
        } catch {
            Current.Log.error("Failed to fetch entity registry for CarPlay cameras: \(error.localizedDescription)")
            return []
        }
    }

    // MARK: - Stills

    /// Loads the missing and outdated stills, first cards first, and shows each as soon as it's in.
    private func refreshSnapshots() {
        // The cards showing them need iOS 26.4.
        guard #available(iOS 26.4, *) else { return }
        snapshotTasks.forEach { $0.cancel() }
        snapshotTasks = []

        let now = Current.date()
        pendingSnapshots = cameras.filter { camera in
            guard camera.isAvailable else { return false }
            guard let date = snapshotDates[camera.entityId] else { return true }
            return now.timeIntervalSince(date) >= Self.snapshotInterval
        }
        guard let serverId = pendingSnapshots.first?.serverId,
              let server = Current.servers.server(forServerIdentifier: serverId),
              let api = Current.api(for: server) else { return }
        snapshotTasks = (0 ..< Self.simultaneousSnapshots).map { _ in
            Task { @MainActor [weak self, loadSnapshot] in
                while !Task.isCancelled, let camera = self?.nextPendingSnapshot() {
                    var image: UIImage?
                    do {
                        image = try await CarPlayCameraStillCache.scaledDown(loadSnapshot(api, camera.entityId))
                    } catch {
                        Current.Log.error("CarPlay failed to load a still of \(camera.entityId): \(error)")
                    }
                    guard !Task.isCancelled else { return }
                    self?.finishSnapshot(image, for: camera)
                }
            }
        }
    }

    private func nextPendingSnapshot() -> CarPlayCamera? {
        pendingSnapshots.isEmpty ? nil : pendingSnapshots.removeFirst()
    }

    private func finishSnapshot(_ image: UIImage?, for camera: CarPlayCamera) {
        snapshotDates[camera.entityId] = Current.date()
        guard let image else { return }
        snapshots[camera.entityId] = image
        stillCache.store(image, for: camera)

        let isRedrawScheduled = !entityIdsToRedraw.isEmpty
        entityIdsToRedraw.insert(camera.entityId)
        guard !isRedrawScheduled else { return }
        DispatchQueue.main.asyncAfter(deadline: .now() + Self.redrawDelay) { [weak self] in
            guard let self else { return }
            let entityIds = entityIdsToRedraw
            entityIdsToRedraw = []
            templateProvider?.updateRows(containing: entityIds)
        }
    }
}
