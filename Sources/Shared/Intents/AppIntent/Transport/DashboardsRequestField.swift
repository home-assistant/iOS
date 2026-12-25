import Foundation

/// The fields the dashboards' settings, their resources, the energy configuration and the
/// profile's sheets send their commands with, each by its name on the wire.
///
/// These are the only fields ``DashboardsAppIntent`` sends: a command of theirs is refused with
/// any other, so that one that changes a dashboard cannot be made to change something else.
public enum DashboardsRequestField: String, CaseIterable, Sendable {
    case urlPath = "url_path"
    case mode
    case title
    case icon
    case requireAdmin = "require_admin"
    case showInSidebar = "show_in_sidebar"
    case dashboardId = "dashboard_id"
    case force
    case config
    case key
    case value
    case resourceType = "res_type"
    case url
    case resourceId = "resource_id"
    case moduleId = "mfa_module_id"
    case flowId = "flow_id"
    case userInput = "user_input"
    case energySources = "energy_sources"
    case deviceConsumption = "device_consumption"
    case deviceConsumptionWater = "device_consumption_water"
    case deviceConsumptionGas = "device_consumption_gas"
    case deviceConsumptionHeat = "device_consumption_heat"
    case fixedCosts = "fixed_costs"
    case statisticType = "statistic_type"
    case statisticIds = "statistic_ids"
    case typeFilter = "type_filter"
    case domain

    /// The only way a dashboard is made from the pages: kept by the server.
    public static let storageMode = "storage"

    /// What a command of the pages may be sent with, and what it cannot be sent without. `nil` for
    /// a command that is not theirs.
    public static func fields(of command: DashboardServerCommand)
        -> (allowed: Set<DashboardsRequestField>, required: Set<DashboardsRequestField>)? {
        switch command {
        case .lovelaceDashboards, .panels, .lovelaceInfo, .lovelaceResources, .energyPreferences, .energyInfo,
             .validateEnergy:
            ([], [])
        case .createLovelaceDashboard:
            ([.urlPath, .mode, .title, .icon, .requireAdmin, .showInSidebar], [.urlPath, .mode, .title])
        case .updateLovelaceDashboard:
            ([.dashboardId, .title, .icon, .requireAdmin, .showInSidebar], [.dashboardId])
        case .deleteLovelaceDashboard:
            ([.dashboardId], [.dashboardId])
        case .dashboardConfiguration:
            ([.urlPath, .force], [])
        case .saveDashboardConfiguration:
            ([.urlPath, .config], [.config])
        case .deleteDashboardConfiguration:
            // What is deleted is always said: the overview is a null.
            ([.urlPath], [.urlPath])
        case .updatePanel:
            ([.urlPath, .title, .icon, .requireAdmin, .showInSidebar], [.urlPath])
        case .frontendSystemData, .frontendUserData:
            ([.key], [.key])
        case .setFrontendSystemData, .setFrontendUserData:
            ([.key, .value], [.key, .value])
        case .createLovelaceResource:
            ([.resourceType, .url], [.resourceType, .url])
        case .updateLovelaceResource:
            ([.resourceId, .resourceType, .url], [.resourceId])
        case .deleteLovelaceResource:
            ([.resourceId], [.resourceId])
        case .setupMFA:
            ([.moduleId, .flowId, .userInput], [])
        case .saveEnergyPreferences:
            (
                [
                    .energySources, .deviceConsumption, .deviceConsumptionWater, .deviceConsumptionGas,
                    .deviceConsumptionHeat, .fixedCosts,
                ],
                []
            )
        case .statisticIds:
            ([.statisticType], [])
        case .statisticsMetadata:
            // Which statistics is always said: without them the server sends all it has.
            ([.statisticIds], [.statisticIds])
        case .configEntries:
            ([.typeFilter, .domain], [])
        default:
            nil
        }
    }

    /// Whether a command may be sent with these fields: every one of them is the command's, none
    /// it needs is missing, a dashboard is only made to be kept by the server, what is saved for
    /// everyone or for the user is under a key the pages keep, and a dashboard's stored
    /// configuration is a whole one.
    public static func allows(_ command: DashboardServerCommand, fields: [String: Any]) -> Bool {
        guard let rule = Self.fields(of: command) else {
            return false
        }
        let names = fields.keys.map(DashboardsRequestField.init(rawValue:))
        guard !names.contains(nil) else {
            return false
        }
        let sent = Set(names.compactMap { $0 })
        guard sent.isSubset(of: rule.allowed), rule.required.isSubset(of: sent) else {
            return false
        }
        switch command {
        case .createLovelaceDashboard:
            return fields[DashboardsRequestField.mode.rawValue] as? String == storageMode
        case .frontendSystemData, .setFrontendSystemData:
            return key(in: fields).map(DashboardsFrontendDataKey.everyone.contains) == true
        case .frontendUserData, .setFrontendUserData:
            return key(in: fields).map(DashboardsFrontendDataKey.user.contains) == true
        case .saveDashboardConfiguration:
            return fields[DashboardsRequestField.config.rawValue] is [String: Any]
        case .statisticsMetadata:
            return fields[DashboardsRequestField.statisticIds.rawValue] is [String]
        case .setupMFA:
            // A set-up is started for a module, or one of its steps is answered.
            return sent == [.moduleId] || sent == [.flowId, .userInput]
        default:
            return true
        }
    }

    private static func key(in fields: [String: Any]) -> DashboardsFrontendDataKey? {
        (fields[DashboardsRequestField.key.rawValue] as? String).flatMap(DashboardsFrontendDataKey.init(rawValue:))
    }
}
