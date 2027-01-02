#if !os(macOS)
import Foundation
import HAKit
import Shared
import UIKit

final class CarPlayCamerasViewModel {
    weak var templateProvider: CarPlayCamerasTemplate?

    private let player: CarPlayCameraPlayer
    private let stills: CarPlayCameraStillLoader

    /// Every camera in the last states, before hidden ones are left out.
    private var knownCameras: [CarPlayCamera]?
    private var cameras: [CarPlayCamera] = []
    private var playTask: Task<Void, Never>?
    /// Whether the tab was ever on screen. Until then its cards aren't made: their stills would hold up
    /// the tab that is.
    private var isOpened: Bool

    init(
        player: CarPlayCameraPlayer = CarPlayCameraPlayer(),
        stills: CarPlayCameraStillLoader = CarPlayCameraStillLoader(),
        isOpened: Bool = true
    ) {
        self.isOpened = isOpened
        self.player = player
        self.stills = stills
        stills.onChange = { [weak self] in self?.templateProvider?.updateRows(containing: $0) }
        player.onFailure = { [weak self] in self?.templateProvider?.presentOperationFailure($0) }
    }

    deinit {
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
            stills.restore(updatedCameras)
        }
        knownCameras = updatedCameras
        guard isOpened else { return }
        cameras = arranged(updatedCameras, serverId: serverId)
        templateProvider?.show(cameras: cameras)
        stills.refresh(cameras)
    }

    /// Lets go of the cameras of another server, as this one may never answer.
    func selectServer(id: String) {
        guard let serverId = knownCameras?.first?.serverId, serverId != id else { return }
        stopPlayback()
        stills.cancel()
        knownCameras = nil
        cameras = []
        templateProvider?.showLoading()
    }

    /// The list is on screen again: picks up areas and hidden entities changed since it was built.
    func listWillAppear() {
        // The list can't be on screen while CarPlay's video player covers it, and a camera still starting
        // would open over whatever the driver went on to.
        stopPlayback()
        let isOpening = !isOpened
        isOpened = true
        if let knownCameras {
            let arrangedCameras = knownCameras.first.map { arranged(knownCameras, serverId: $0.serverId) } ?? []
            // Opened for the first time, it also says that there are no cameras.
            if arrangedCameras != cameras || isOpening {
                cameras = arrangedCameras
                templateProvider?.show(cameras: cameras)
            }
        }
        stills.refresh(cameras)
    }

    func snapshot(for camera: CarPlayCamera) -> UIImage? {
        stills.still(for: camera)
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
}
#endif
