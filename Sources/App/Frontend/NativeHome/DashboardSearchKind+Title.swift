import HADashboardUIKit
import Shared

extension DashboardSearchKind {
    /// What the section of results of this kind is called.
    var sectionTitle: String {
        switch self {
        case .page: FrontendStrings.uiCommonSubpageTabs
        case .setting: FrontendStrings.panelConfig
        case .entity: FrontendStrings.uiPanelConfigDevicesEntitiesEntities
        case .device: L10n.NativeHome.Search.Section.devices
        case .area: FrontendStrings.uiPanelLovelaceStrategyAreasAreas
        }
    }
}
