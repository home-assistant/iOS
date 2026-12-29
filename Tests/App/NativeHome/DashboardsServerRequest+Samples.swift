import Foundation
import HADashboardKit
@testable import HomeAssistant
@testable import Shared

extension DashboardsServerRequest {
    /// One of every request the dashboards' pages send, with what each carries: the nulls some
    /// are sent with, a whole dashboard, a step of a multi-factor authentication set-up.
    static var samples: [DashboardsServerRequest] {
        let draft = DashboardDraft(title: "Garden", icon: "mdi:flower", urlPath: "dashboard-garden")
        return [
            .dashboards, .panels, .createDashboard(draft), .updateDashboard(id: "dashboard_garden", draft),
            .deleteDashboard(id: "dashboard_garden"), .dashboardConfig(urlPath: nil, force: false),
            .dashboardConfig(urlPath: "dashboard-garden", force: true),
            .saveDashboardConfig(urlPath: "dashboard-garden", config: ["views": [["title": "Home"]]]),
            .saveDashboardConfig(urlPath: nil, config: ["views": []]),
            .deleteDashboardConfig(urlPath: "dashboard-garden"), .deleteDashboardConfig(urlPath: nil),
            .updatePanel(urlPath: "energy", PanelUpdates(title: .some("Power"), showsInSidebar: .some(false))),
            .updatePanel(urlPath: "energy", .reset),
            .systemData(.core), .systemData(.energy), .saveSystemData(.core, ["default_panel": "dashboard-garden"]),
            .lovelaceInfo, .resources, .createResource(type: .module, url: "/local/card.js"),
            .updateResource(id: "abc", type: .css, url: "/local/card.css"), .deleteResource(id: "abc"),
            .userData(.sidebar), .userData(.core), .saveUserData(.sidebar, ["panelOrder": ["home"]]),
            .startMFASetup(moduleId: "totp"), .submitMFASetup(flowId: "flow1", userInput: ["code": "123456"]),
            .energyPreferences, .saveEnergyPreferences(["energy_sources": [], "device_consumption": []]),
            .energyInfo, .validateEnergy, .statisticIds(type: nil), .statisticIds(type: .sum),
            .statisticsMetadata(ids: ["sensor.energy"]),
            .configEntries(domain: "forecast_solar", types: ["service"]),
        ]
    }

    /// The requests the kit declares that no page sends yet: they are not the intent's to send.
    static var unsentSamples: [DashboardsServerRequest] {
        [
            .updateEntityOptions(entityId: "light.desk", domain: "light", options: ["favorite_colors": []]),
            .entityRegistryEntry(entityId: "light.desk"), .vacuumSegments(entityId: "vacuum.robot"),
            .disableMFA(moduleId: "totp"),
        ]
    }

    /// The fields the request is sent with, as they are handed to its App Intent.
    var sentFields: [String: Any]? {
        data.jsonText?.data(using: .utf8).flatMap { try? JSONSerialization.jsonObject(with: $0) as? [String: Any] }
    }
}
