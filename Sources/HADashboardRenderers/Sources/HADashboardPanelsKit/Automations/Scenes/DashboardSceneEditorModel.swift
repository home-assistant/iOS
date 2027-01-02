import Foundation
import HADashboardUIKit
import SwiftUI

/// What the scene editor holds and does, without its views (`ha-scene-editor`): the scene as it
/// is being edited beside the one the server has, its two modes, saving, removing, and putting
/// the home back as it was when Live Edit is left.
@MainActor
final class DashboardSceneEditorModel: ObservableObject {
    typealias Server = (AutomationsServerRequest) async -> Result<HADashboardValue, DashboardPanelError>

    enum Phase: Equatable {
        case loading
        case failed(String?)
        case loaded
    }

    private let server: Server
    private let initialConfig: HADashboardValue?
    /// The state of an entity as a scene keeps it, when the home has the entity.
    var currentState: (String) -> HADashboardValue? = { _ in nil }
    /// The time a new scene's id is made of.
    var now: () -> Date = Date.init

    @Published private(set) var phase = Phase.loading
    @Published var config = SceneConfig()
    @Published private(set) var saved = SceneConfig()
    @Published private(set) var id: String?
    @Published private(set) var mode = DashboardSceneEditorMode.review
    @Published private(set) var isSaving = false
    @Published var error: String?
    /// What the scene's entities were before Live Edit changed them, to put back when it is left.
    @Published private(set) var storedStates: [String: HADashboardValue] = [:]
    /// Whether the scene is being applied to the home, or the home put back.
    @Published private(set) var isSwitching = false

    init(sceneId: String?, initialConfig: HADashboardValue? = nil, server: @escaping Server) {
        self.id = sceneId
        self.initialConfig = initialConfig
        self.server = server
    }

    var isDirty: Bool {
        // Also while the home is being changed, or is still to be put back.
        id == nil || mode == .live || isSwitching || !storedStates.isEmpty || config != saved
    }

    func load() async {
        guard phase != .loaded else {
            return
        }
        guard let id else {
            // A new scene is made in Live Edit, as the frontend starts one.
            config = SceneConfig(initialConfig ?? ["name": "", "entities": .object([:])])
            for entityId in config.entities.keys {
                store(entityId)
            }
            mode = .live
            phase = .loaded
            return
        }
        switch await server(.config(kind: .scene, id: id)) {
        case let .success(value):
            config = SceneConfig(value)
            if config.fields["entities"] == nil {
                config.entities = [:]
            }
            saved = config
            phase = .loaded
        case let .failure(failure):
            phase = .failed(failure.message)
        }
    }

    private func store(_ entityId: String) {
        if storedStates[entityId] == nil, let state = currentState(entityId) {
            storedStates[entityId] = state
        }
    }

    /// Adds an entity with the state it is in, on its own or as part of a device.
    func add(entityId: String, entityOnly: Bool) {
        guard config.entities[entityId] == nil, let state = currentState(entityId) else {
            return
        }
        store(entityId)
        config.add(entityId: entityId, state: state, entityOnly: entityOnly)
    }

    func remove(entityIds: [String]) {
        for entityId in entityIds {
            config.remove(entityId: entityId)
        }
    }

    /// What the scene holds once it is saved from Live Edit: its entities as they are now
    /// (`_generateConfigFromLive`). An entity the home no longer has is left out.
    private func captured() -> SceneConfig {
        var captured = config
        let entityOnly = config.entityOnly
        captured.entities = [:]
        captured.fields["metadata"] = nil
        for entityId in config.entities.keys.sorted() {
            if let state = currentState(entityId) {
                captured.add(entityId: entityId, state: state, entityOnly: entityOnly.contains(entityId))
            }
        }
        return captured
    }

    /// Saves the scene, a new one under a new id. `false` when the server refused.
    func save() async -> Bool {
        guard !isSaving else {
            return false
        }
        isSaving = true
        defer { isSaving = false }
        if mode == .live {
            config = captured()
        }
        let savedId = id ?? String(Int(now().timeIntervalSince1970 * 1000))
        switch await server(.save(kind: .scene, id: savedId, config: config.value)) {
        case .success:
            id = savedId
            saved = config
            error = nil
            return true
        case let .failure(failure):
            error = failure.message ?? ""
            return false
        }
    }

    func delete() async -> Bool {
        guard let id else {
            return false
        }
        switch await server(.delete(kind: .scene, id: id)) {
        case .success:
            return true
        case let .failure(failure):
            error = failure.message ?? ""
            return false
        }
    }

    /// Applies the scene to the home and edits it there: what its entities were is kept to be put
    /// back. When the server refuses, nothing changed and the scene stays in review.
    func enterLive(sceneEntityId: String?) async {
        guard !isSwitching else {
            return
        }
        isSwitching = true
        defer { isSwitching = false }
        // Some may be there from a Live Edit whose home could not be put back.
        let before = storedStates
        for entityId in config.entities.keys {
            store(entityId)
        }
        if let sceneEntityId,
           case let .failure(failure) = await server(.activateScene(entityId: sceneEntityId)) {
            storedStates = before
            error = failure.message ?? ""
            return
        }
        error = nil
        mode = .live
    }

    /// Leaves Live Edit: the home is put back as it was before. `false` when the server refused, and
    /// what it was is then kept, for Live Edit to put back the next time it is left.
    @discardableResult
    func exitLive() async -> Bool {
        guard !isSwitching else {
            return false
        }
        isSwitching = true
        defer { isSwitching = false }
        mode = .review
        if !storedStates.isEmpty,
           case let .failure(failure) = await server(.applyScene(entities: .object(storedStates))) {
            error = failure.message ?? ""
            return false
        }
        storedStates = [:]
        return true
    }

    @discardableResult
    func perform(_ request: AutomationsServerRequest) async -> HADashboardValue? {
        switch await server(request) {
        case let .success(value):
            return value
        case let .failure(failure):
            error = failure.message ?? ""
            return nil
        }
    }
}
