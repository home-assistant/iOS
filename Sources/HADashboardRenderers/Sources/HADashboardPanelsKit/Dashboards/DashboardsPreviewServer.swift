import Foundation
import HADashboardUIKit

/// What ``DashboardPanelsPreviewHost`` answers the dashboards slice's pages with: the dashboards,
/// panels and resources of a small home, its energy configuration, its sidebar. What a page
/// changes is kept, so a preview and the demo show it; every request is recorded.
@MainActor
public final class DashboardsPreviewServer {
    /// What the server says to every request while it is set: to draw a failure.
    public var refusal: DashboardPanelError?
    /// What the pages asked, oldest first.
    public private(set) var requests: [DashboardsServerRequest] = []
    public var dashboards: [HADashboardValue] = DashboardsPreviewFixtures.dashboards
    public var panels: [String: HADashboardValue] = DashboardsPreviewFixtures.panels
    public var resources: [HADashboardValue] = DashboardsPreviewFixtures.resources
    public var resourceMode = DashboardConfigMode.storage
    public var systemData: [String: HADashboardValue] = [:]
    public var userData: [String: HADashboardValue] = [:]
    /// The configurations stored for dashboards, by address.
    public var configs: [String: HADashboardValue] = [:]
    /// The energy configuration, list by list.
    public var energyPreferences: [String: HADashboardValue] = DashboardsPreviewFixtures.energyPreferences
    /// What the server finds wrong with the energy configuration.
    public var energyValidation: HADashboardValue = DashboardsPreviewFixtures.energyValidation
    /// What the recorder has statistics of.
    public var statisticIds: HADashboardValue = DashboardsPreviewFixtures.statisticIds
    private var nextId = 1

    public init() {}

    /// The answer to a request, as a server would give it.
    // One arm a command.
    public func answer(_ request: DashboardsServerRequest) -> Result<HADashboardValue, DashboardPanelError> {
        requests.append(request)
        if let refusal {
            return .failure(refusal)
        }
        switch request {
        case .dashboards:
            return .success(.array(dashboards))
        case .panels:
            return .success(.object(panels))
        case let .createDashboard(draft):
            guard !dashboards.contains(where: { $0["url_path"]?.stringValue == draft.urlPath }) else {
                return .failure(DashboardPanelError(message: "url_path already exists"))
            }
            var created = draft.createFields
            created["id"] = .string(draft.urlPath.replacingOccurrences(of: "-", with: "_"))
            dashboards.append(.object(created))
            return .success(.object(created))
        case let .updateDashboard(id, draft):
            guard let index = dashboards.firstIndex(where: { $0["id"]?.stringValue == id }) else {
                return .failure(DashboardPanelError(message: "Unable to find dashboard_id \(id)"))
            }
            let updated = (dashboards[index].objectValue ?? [:]).merging(draft.updateFields) { _, new in new }
            dashboards[index] = .object(updated)
            return .success(.object(updated))
        case let .deleteDashboard(id):
            dashboards.removeAll { $0["id"]?.stringValue == id }
            return .success(.null)
        case let .dashboardConfig(urlPath, _):
            guard let config = configs[urlPath ?? ""] else {
                return .failure(DashboardPanelError(message: "Unknown config specified: \(urlPath ?? "")"))
            }
            return .success(config)
        case let .saveDashboardConfig(urlPath, config):
            configs[urlPath ?? ""] = config
            return .success(.null)
        case let .deleteDashboardConfig(urlPath):
            configs[urlPath ?? ""] = nil
            return .success(.null)
        case let .updatePanel(urlPath, updates):
            var panel = panels[urlPath]?.objectValue ?? [:]
            let defaults = DashboardsPreviewFixtures.panels[urlPath]?.objectValue ?? [:]
            for (key, value) in updates.fields {
                panel[key] = value == .null ? defaults[key] ?? .null : value
            }
            panels[urlPath] = .object(panel)
            return .success(.null)
        case let .systemData(key):
            return .success(["value": systemData[key.rawValue] ?? .null])
        case let .saveSystemData(key, value):
            systemData[key.rawValue] = value
            return .success(.null)
        case .lovelaceInfo:
            return .success(["resource_mode": .string(resourceMode.rawValue)])
        case .resources:
            return .success(.array(resources))
        case let .createResource(type, url):
            let created: HADashboardValue = [
                "id": .string("preview\(nextId)"), "type": .string(type.rawValue), "url": .string(url),
            ]
            nextId += 1
            resources.append(created)
            return .success(created)
        case let .updateResource(id, type, url):
            let updated: HADashboardValue = ["id": .string(id), "type": .string(type.rawValue), "url": .string(url)]
            resources = resources.map { $0["id"]?.stringValue == id ? updated : $0 }
            return .success(updated)
        case let .deleteResource(id):
            resources.removeAll { $0["id"]?.stringValue == id }
            return .success(.null)
        case let .userData(key):
            return .success(["value": userData[key.rawValue] ?? .null])
        case let .saveUserData(key, value):
            userData[key.rawValue] = value
            return .success(.null)
        case .startMFASetup:
            return .success(DashboardsPreviewFixtures.mfaSetupForm(errors: [:]))
        case let .submitMFASetup(_, userInput):
            // The fixture's authenticator accepts one code.
            guard userInput["code"]?.stringValue == DashboardsPreviewFixtures.mfaCode else {
                return .success(DashboardsPreviewFixtures.mfaSetupForm(errors: ["base": "invalid_code"]))
            }
            return .success([
                "type": "create_entry", "flow_id": "mfa1", "handler": "totp", "title": "Authenticator app",
            ])
        case .disableMFA:
            return .success(.null)
        case .energyPreferences:
            return .success(.object(energyPreferences))
        case let .saveEnergyPreferences(preferences):
            // Each list that is sent replaces the one kept, as the server stores them.
            energyPreferences.merge(preferences.objectValue ?? [:]) { _, new in new }
            return .success(.object(energyPreferences))
        case .energyInfo:
            return .success(["cost_sensors": [:], "solar_forecast_domains": ["forecast_solar"]])
        case .validateEnergy:
            return .success(energyValidation)
        case .statisticIds:
            return .success(statisticIds)
        case .statisticsMetadata:
            return .success(statisticIds)
        case .configEntries:
            return .success([["entry_id": "forecast1", "domain": "forecast_solar", "title": "Roof, south"]])
        default:
            return .failure(DashboardPanelError(message: nil))
        }
    }
}
