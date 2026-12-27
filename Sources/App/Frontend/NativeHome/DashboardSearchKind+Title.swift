import HADashboardUIKit
import Shared

extension DashboardSearchKind {
    /// What the section of results of this kind is called.
    var sectionTitle: String {
        switch self {
        case .page: FrontendStrings.uiCommonSubpageTabs
        case .setting: FrontendStrings.uiDialogsEntityRegistrySettings
        case .entity: FrontendStrings.uiPanelConfigDevicesEntitiesEntities
        case .device: FrontendStrings.uiPanelConfigLorawanDevices
        case .area: FrontendStrings.uiPanelLovelaceStrategyAreasAreas
        }
    }
}
