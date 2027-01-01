import HADashboardRuntimeKit
import HADashboardUIKit

/// The dashboard the editor's previews, the demo and the snapshots edit: a view of each layout, on the
/// entities of ``DashboardPanelsPreviewFixtures``.
@MainActor
public enum DashboardEditorDemoFixtures {
    /// The dashboard's address.
    public static let urlPath = "my-home"

    public static let sectionsView: HADashboardValue = [
        "type": "sections",
        "title": "Home",
        "path": "home",
        "icon": "mdi:home",
        "header": ["card": ["type": "markdown", "text_only": true, "content": "# Hello Anna"]],
        "badges": [
            ["type": "entity", "entity": "light.ceiling"],
            ["type": "entity", "entity": "lock.front_door"],
        ],
        "sections": [
            [
                "type": "grid",
                "cards": [
                    ["type": "heading", "heading": "Living room", "icon": "mdi:sofa"],
                    ["type": "tile", "entity": "light.ceiling"],
                    ["type": "tile", "entity": "lock.front_door"],
                    ["type": "custom:my-card", "entity": "light.ceiling"],
                ],
            ],
            ["type": "grid", "title": "Kitchen", "cards": [["type": "tile", "entity": "light.ceiling"]]],
            ["strategy": ["type": "area", "area": "kitchen"]],
        ],
        "cards": [["type": "tile", "entity": "light.ceiling"]],
    ]

    public static let configuration: HADashboardValue = [
        "title": "My home",
        "views": [
            sectionsView,
            [
                "title": "Cards",
                "path": "cards",
                "badges": [["type": "entity", "entity": "light.ceiling"]],
                "cards": [
                    ["type": "entities", "title": "Lights", "entities": ["light.ceiling", "lock.front_door"]],
                    ["type": "tile", "entity": "light.ceiling"],
                ],
            ],
            [
                "title": "Sidebar",
                "type": "sidebar",
                "cards": [
                    ["type": "entities", "entities": ["light.ceiling"]],
                    ["type": "tile", "entity": "lock.front_door", "view_layout": ["position": "sidebar"]],
                ],
            ],
            [
                "title": "Panel",
                "type": "panel",
                "cards": [["type": "tile", "entity": "light.ceiling"], ["type": "tile", "entity": "lock.front_door"]],
            ],
            ["title": "Generated", "strategy": ["type": "original-states"]],
        ],
    ]

    /// A server that keeps ``configuration`` at ``urlPath``.
    public static func host(
        configuration: HADashboardValue = DashboardEditorDemoFixtures.configuration
    ) -> DashboardPanelsPreviewHost {
        let host = DashboardPanelsPreviewHost()
        host.dashboardsServer.configs[urlPath] = configuration
        host.dashboardsServer.dashboards.append([
            "id": "my_home", "url_path": .string(urlPath), "title": "My home", "mode": "storage",
            "require_admin": false, "show_in_sidebar": true,
        ])
        return host
    }

    /// The model of the editor, which reads the dashboard when it is drawn.
    static func model(host: DashboardPanelsPreviewHost? = nil, viewIndex: Int = 0) -> DashboardEditorModel {
        let host = host ?? Self.host()
        return DashboardEditorModel(
            urlPath: urlPath,
            viewIndex: viewIndex,
            clipboard: DashboardClipboard(),
            strings: DashboardEditorStrings(),
            store: { DashboardEditorServerStore(host: host, urlPath: $0) }
        )
    }
}
