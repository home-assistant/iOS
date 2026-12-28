import HADashboardUIKit
import Shared

/// What a search is narrowed to, as the frontend's quick bar narrows it by its sections.
enum NativeHomeSearchScope: String, CaseIterable, Hashable {
    case all
    case pages
    case entities
    case devices
    case areas

    var title: String {
        switch self {
        case .all: FrontendStrings.uiPanelConfigIntegrationsConnectionAll
        case .pages: FrontendStrings.uiCommonSubpageTabs
        case .entities: FrontendStrings.uiPanelConfigDevicesEntitiesEntities
        case .devices: FrontendStrings.uiComponentsTargetPickerTypeDevices
        case .areas: FrontendStrings.uiPanelLovelaceStrategyAreasAreas
        }
    }

    /// The kinds of result the scope lists. Pages take the settings with them.
    var kinds: Set<DashboardSearchKind> {
        switch self {
        case .all: Set(DashboardSearchKind.allCases)
        case .pages: [.page, .setting]
        case .entities: [.entity]
        case .devices: [.device]
        case .areas: [.area]
        }
    }

    /// The scopes someone can narrow to: devices and areas are an administrator's to search.
    static func available(isAdmin: Bool) -> [NativeHomeSearchScope] {
        isAdmin ? allCases : [.all, .pages, .entities]
    }
}
