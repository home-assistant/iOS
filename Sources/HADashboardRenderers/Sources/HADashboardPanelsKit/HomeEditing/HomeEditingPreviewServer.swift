import Foundation
import HADashboardUIKit

/// What the preview host answers the editors around the home dashboard from, and what they saved
/// to it, for previews and tests.
@MainActor
public final class HomeEditingPreviewServer {
    /// What is kept for everyone, by key.
    public var systemData: [String: HADashboardValue] = [
        "home": [
            "favorite_entities": ["light.ceiling", "climate.living_room"],
            "shortcuts": [
                ["type": "summary", "key": "light"],
                ["type": "summary", "key": "climate", "hidden": true],
                ["type": "custom", "path": "/map", "label": "Where is everyone", "color": "teal"],
            ],
        ],
        "security": [
            "favorite_entities": ["lock.front_door"],
            "alert_entities": [
                ["entity": "alarm_control_panel.home"],
                ["entity": "lock.front_door", "severity": "alert"],
            ],
            "hidden": ["camera.garden"],
        ],
    ]
    /// The sidebar's panels.
    public var panels: HADashboardValue = [
        "home": ["url_path": "home", "title": "home", "icon": "mdi:home", "component_name": "home"],
        "map": ["url_path": "map", "title": "map", "icon": "mdi:map", "component_name": "lovelace"],
        "energy": ["url_path": "energy", "title": "energy", "icon": "mdi:lightning-bolt", "component_name": "energy"],
        "profile": ["url_path": "profile", "component_name": "profile"],
    ]
    /// The configurations of the user's dashboards, by their address.
    public var dashboards: [String: HADashboardValue] = [
        "map": ["views": [["title": "Around the house", "path": "around"], ["path": "far_away", "icon": "mdi:earth"]]],
    ]
    /// The pages of the apps, by their slug.
    public var appPanels: HADashboardValue = ["core_ssh": ["title": "Terminal", "icon": "mdi:console"]]
    /// Whether a save is taken; `false` draws the editors' failure.
    public var acceptsSaves = true
    /// What was saved, oldest first.
    public private(set) var saved: [HomeEditingServerRequest] = []

    public init() {}

    public func answer(_ request: HomeEditingServerRequest) -> Result<HADashboardValue, DashboardPanelError> {
        switch request {
        case let .systemData(key):
            return .success(["value": systemData[key.rawValue] ?? .null])
        case let .saveSystemData(key, value):
            guard acceptsSaves else {
                return .failure(DashboardPanelError(message: nil))
            }
            saved.append(request)
            systemData[key.rawValue] = value
            return .success(.null)
        case .panels:
            return .success(panels)
        case let .dashboardConfiguration(urlPath):
            guard let configuration = dashboards[urlPath] else {
                return .failure(DashboardPanelError(message: "No config found."))
            }
            return .success(configuration)
        case .appPanels:
            return .success(["panels": appPanels])
        }
    }
}
