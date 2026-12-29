import Foundation
import HAKit
@testable import HomeAssistant
@testable import Shared

/// A server for the native home to follow in tests: installed in `Current` with a connection that
/// answers every question the dashboards ask about a small home (a kitchen with a light, a camera
/// and a sensor, an admin user, a few of the user's own dashboards).
///
/// Change ``replies`` or ``dashboards`` before the view model asks to change what it is told, and
/// put a command in ``failing`` to have it refused.
final class NativeHomeServerStub {
    let servers: FakeServerManager
    let server: Server
    let connection: NativeHomeStubConnection

    /// The answer to each command, by its name.
    var replies: [String: HAData]
    /// The configuration of each of the user's dashboards, by its address (`lovelace` for the
    /// default one). A dashboard missing here is refused as having none.
    var dashboards: [String: HAData]
    /// The commands the server refuses.
    var failing: Set<String> = []

    /// - Parameter installsAPI: whether the server can be asked at once. Without, ``installAPI()``
    ///   gives it its connection later, as one that is reached after launch.
    init(installsAPI: Bool = true) {
        let servers = FakeServerManager()
        let server = servers.add(identifier: .init(rawValue: "native-home-\(UUID().uuidString)"), serverInfo: .fake())
        self.servers = servers
        self.server = server
        self.replies = Self.defaultReplies
        self.dashboards = Self.defaultDashboards
        let connection = NativeHomeStubConnection { _ in .failure(.internal(debugDescription: "not ready")) }
        self.connection = connection
        connection.respond = { [weak self] request in
            self?.answer(request) ?? .failure(.internal(debugDescription: "the server is gone"))
        }
        Current.servers = servers
        if installsAPI {
            installAPI()
        } else {
            Current.resetAPICache(for: [server.identifier])
            server.info.connection.set(address: nil, for: .external)
        }
    }

    /// Gives the server its connection, as when it is reached.
    func installAPI() {
        server.info.connection.set(address: URL(string: "http://homeassistant.invalid:8123"), for: .external)
        _ = server.info.connection.evaluateActiveURL()
        let api = HomeAssistantAPI(server: server)
        api.connection = connection
        Current.setCachedApi(api, for: server.identifier)
    }

    /// Sends the states of the home, in the compressed form the server sends them in.
    @discardableResult
    func sendStates(_ states: [String: [String: Any]] = NativeHomeServerStub.defaultStates) -> Int {
        connection.emit(HAData(value: ["a": states]), to: "subscribe_entities")
    }

    private func answer(_ request: HARequest) -> Result<HAData, HAError> {
        let command = request.type.command
        if failing.contains(command) {
            return .failure(.internal(debugDescription: "refused \(command)"))
        }
        if command == DashboardServerCommand.dashboardConfiguration.rawValue {
            let urlPath = request.data["url_path"] as? String ?? "lovelace"
            return dashboards[urlPath].map { .success($0) }
                ?? .failure(.external(.init(code: "config_not_found", message: "No config found.")))
        }
        return replies[command].map { .success($0) } ?? .success(.empty)
    }

    static let defaultStates: [String: [String: Any]] = [
        "light.kitchen": ["s": "on", "a": ["friendly_name": "Kitchen light"], "c": "c1", "lc": 1_700_000_000.0],
        "camera.door": ["s": "idle", "a": ["friendly_name": "Door"], "c": "c2", "lc": 1_700_000_000.0],
        "sensor.temperature": [
            "s": "21",
            "a": ["friendly_name": "Temperature", "unit_of_measurement": "°C", "device_class": "temperature"],
            "c": "c3",
            "lc": 1_700_000_000.0,
        ],
    ]

    static let defaultReplies: [String: HAData] = [
        "get_config": HAData(value: [
            "components": ["conversation", "lovelace", "light", "camera", "sensor"],
            "state": "RUNNING",
            "recovery_mode": false,
            "unit_system": ["temperature": "°C", "length": "km"],
            "time_zone": "UTC",
            "currency": "EUR",
        ]),
        "auth/current_user": HAData(value: ["id": "user-1", "name": "Ann", "is_admin": true]),
        "config/area_registry/list": HAData(value: [
            ["area_id": "kitchen", "name": "Kitchen", "floor_id": "ground", "aliases": [], "labels": []],
        ]),
        "config/floor_registry/list": HAData(value: [["floor_id": "ground", "name": "Ground", "level": 0]]),
        "config/device_registry/list": HAData(value: [[String: Any]]()),
        "config/entity_registry/list_for_display": HAData(value: [
            "entity_categories": ["0": "config", "1": "diagnostic"],
            "entities": [
                ["ei": "light.kitchen", "ai": "kitchen", "pl": "hue"],
                ["ei": "camera.door", "ai": "kitchen", "pl": "generic"],
                ["ei": "sensor.temperature", "ai": "kitchen", "pl": "demo"],
            ],
        ]),
        "get_panels": HAData(value: [
            "lovelace": ["component_name": "lovelace", "url_path": "lovelace", "title": "Overview",
                         "config": ["mode": "storage"]],
            "rooms": ["component_name": "lovelace", "url_path": "rooms", "title": "Rooms",
                      "config": ["mode": "storage"]],
            "files": ["component_name": "lovelace", "url_path": "files", "title": "Files",
                      "config": ["mode": "yaml"]],
            "strategic": ["component_name": "lovelace", "url_path": "strategic", "title": "Strategic",
                          "config": ["mode": "storage"]],
            "energy": ["component_name": "energy", "url_path": "energy", "title": "Energy"],
            "history": ["component_name": "history", "url_path": "history", "title": "History"],
        ]),
        "frontend/get_icons": HAData(value: ["resources": [String: Any]()]),
        "frontend/get_themes": HAData(value: ["themes": [String: Any](), "default_theme": "default"]),
        "frontend/get_translations": HAData(value: ["resources": [String: Any]()]),
        "get_states": HAData(value: [["entity_id": "light.kitchen"], ["entity_id": "sensor.temperature"]]),
        "repairs/list_issues": HAData(value: [
            "issues": [["issue_id": "a", "domain": "demo", "ignored": false],
                       ["issue_id": "b", "domain": "demo", "ignored": true]],
        ]),
    ]

    static let defaultDashboards: [String: HAData] = [
        "rooms": HAData(value: [
            "title": "Rooms",
            "views": [
                [
                    "title": "Main",
                    "path": "main",
                    "icon": "mdi:home",
                    "cards": [["type": "entities", "entities": ["light.kitchen"]]],
                ],
                [
                    "title": "Second",
                    "path": "second",
                    "icon": "mdi:sofa",
                    "cards": [["type": "markdown", "content": "Hello"]],
                ],
                [
                    "title": "Hidden",
                    "path": "hidden",
                    "subview": true,
                    "back_path": "/rooms/main",
                    "cards": [["type": "markdown", "content": "Below"]],
                ],
            ],
        ]),
        "strategic": HAData(value: ["strategy": ["type": "custom:made-up"]]),
    ]
}
